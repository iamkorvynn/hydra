import 'package:flutter/foundation.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/models/reminder_schedule.dart';
import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/export_formatter.dart';
import 'package:hydra/utils/hydration_insights.dart';
import 'package:hydra/utils/pattern_calculator.dart';
import 'package:hydra/utils/reminder_calculator.dart';
import 'package:hydra/utils/streak_calculator.dart';

/// Action types supported by single-step undo.
enum UndoActionType { added, deleted, edited }

/// Captures the reversible state change for the most recent entry mutation.
@immutable
class UndoRecord {
  const UndoRecord({
    required this.type,
    required this.entry,
    this.previousEntry,
    required this.description,
  });

  final UndoActionType type;
  final WaterEntry entry;
  final WaterEntry? previousEntry;
  final String description;
}

/// Central reactive state controller coordinating repositories, analytics, and reminders.
class HydraController extends ChangeNotifier {
  HydraController({
    required this.waterRepository,
    required this.settingsRepository,
    required this.notificationClient,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final WaterRepository waterRepository;
  final SettingsRepository settingsRepository;
  final HydrationNotificationClient notificationClient;
  final DateTime Function() _clock;

  bool _isLoading = false;
  bool _isInitialized = false;
  HydraSettings _settings = const HydraSettings();
  List<WaterEntry> _allEntries = const [];
  Map<String, int> _dailyTotals = const {};
  Map<String, int> _dailyCounts = const {};
  Map<String, List<WaterEntry>> _entriesByDay = const {};
  StreakStats _streakStats = StreakStats.empty;
  HydrationPatterns _patterns = PatternCalculator.computeAll(
    entries: const [],
    goalMl: HydraSettings.defaultDailyGoalMl,
  );
  UndoRecord? _lastUndo;
  ReminderPlan? _lastAppliedPlan;

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  HydraSettings get settings => _settings;
  List<WaterEntry> get allEntries => _allEntries;
  Map<String, int> get dailyTotals => _dailyTotals;
  Map<String, int> get dailyCounts => _dailyCounts;
  StreakStats get streakStats => _streakStats;
  HydrationPatterns get patterns => _patterns;
  UndoRecord? get lastUndo => _lastUndo;
  bool get canUndo => _lastUndo != null;
  ReminderPlan? get lastAppliedPlan => _lastAppliedPlan;

  /// Current local time from the injected clock.
  DateTime get now => _clock();

  /// Summary for today's local date.
  DailySummary get todaySummary => summaryForDay(now);

  /// Entries logged today, newest first.
  List<WaterEntry> get todayEntries => entriesForDay(now);

  /// Up to 10 most recent entries across all days.
  List<WaterEntry> get recentEntries =>
      _allEntries.take(10).toList(growable: false);

  /// Evaluates today's intake pace relative to waking hours.
  HydrationPace get todayPace => HydrationInsights.evaluatePace(
        todaySummary: todaySummary,
        settings: _settings,
        now: now,
      );

  /// Next scheduled daily reminder timestamp, or null when reminders are off.
  DateTime? get nextReminderAt => HydrationInsights.nextReminderTime(
        settings: _settings,
        now: now,
      );

  /// Celebratory label when the current streak hits a milestone.
  String? get streakMilestone =>
      HydrationInsights.streakMilestoneLabel(_streakStats.currentStreak);

  /// True when user has an active streak from yesterday not yet secured today.
  bool get streakAtRisk =>
      _streakStats.currentStreak > 0 && !todaySummary.isGoalMet;

  /// Top 5 highest-intake days across recorded history.
  List<DailySummary> get topBestDays => HydrationInsights.topBestDays(
        _allEntries,
        goalMl: _settings.dailyGoalMl,
      );

  /// Loads initial settings and entries from SQLite without seeding demo data.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      await notificationClient.initialize();
      await _reloadState();
      await _syncReminders();
      _isInitialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refreshes all in-memory projections from SQLite.
  Future<void> refresh() async {
    await _reloadState();
    notifyListeners();
  }

  /// Logs a water intake [amountMl] at [timestamp] (defaults to [now]).
  Future<WaterEntry> addWater(
    int amountMl, {
    DateTime? timestamp,
    String? note,
  }) async {
    final cleanedNote = note?.trim();
    final inserted = await waterRepository.insertEntry(
      WaterEntry(
        amountMl: amountMl,
        timestamp: timestamp ?? now,
        note: (cleanedNote == null || cleanedNote.isEmpty) ? null : cleanedNote,
      ),
    );
    _lastUndo = UndoRecord(
      type: UndoActionType.added,
      entry: inserted,
      description: 'Added ${inserted.amountMl} ml',
    );
    await _reloadState();
    await _syncReminders();
    notifyListeners();
    return inserted;
  }

  /// Updates an existing [updated] water entry.
  Future<void> updateEntry(WaterEntry updated) async {
    if (updated.id == null) {
      throw ArgumentError('Cannot update WaterEntry without id');
    }
    final previous = await waterRepository.getEntryById(updated.id!);
    final cleanedNote = updated.note?.trim();
    final normalized = updated.copyWith(
      note: (cleanedNote == null || cleanedNote.isEmpty) ? null : cleanedNote,
      clearNote: cleanedNote == null || cleanedNote.isEmpty,
    );
    await waterRepository.updateEntry(normalized);
    if (previous != null) {
      _lastUndo = UndoRecord(
        type: UndoActionType.edited,
        entry: normalized,
        previousEntry: previous,
        description: 'Updated ${normalized.amountMl} ml',
      );
    }
    await _reloadState();
    await _syncReminders();
    notifyListeners();
  }

  /// Deletes [entry] and stores an undo record to restore it.
  Future<void> deleteEntry(WaterEntry entry) async {
    if (entry.id == null) return;
    await waterRepository.deleteEntry(entry.id!);
    _lastUndo = UndoRecord(
      type: UndoActionType.deleted,
      entry: entry,
      description: 'Removed ${entry.amountMl} ml',
    );
    await _reloadState();
    await _syncReminders();
    notifyListeners();
  }

  /// Reverts the most recent add, edit, or delete operation.
  Future<bool> undoLastAction() async {
    final record = _lastUndo;
    if (record == null) return false;
    _lastUndo = null;

    switch (record.type) {
      case UndoActionType.added:
        if (record.entry.id != null) {
          await waterRepository.deleteEntry(record.entry.id!);
        }
      case UndoActionType.deleted:
        await waterRepository.restoreEntry(record.entry);
      case UndoActionType.edited:
        if (record.previousEntry != null) {
          await waterRepository.updateEntry(record.previousEntry!);
        }
    }

    await _reloadState();
    await _syncReminders();
    notifyListeners();
    return true;
  }

  /// Updates and persists [newSettings], recalculating goals and reminders.
  Future<void> updateSettings(HydraSettings newSettings) async {
    await settingsRepository.saveSettings(newSettings);
    _settings = newSettings;
    _recomputeProjections();
    await _syncReminders();
    notifyListeners();
  }

  /// Requests OS notification permission if required on the current platform.
  Future<bool> requestNotificationPermissions() =>
      notificationClient.requestPermissions();

  /// Deletes all logged entries and resets settings back to clean defaults.
  Future<void> clearAllData() async {
    await waterRepository.clearAllEntries();
    await settingsRepository.resetSettings();
    _lastUndo = null;
    await _reloadState();
    await notificationClient.cancelAll();
    _lastAppliedPlan = null;
    notifyListeners();
  }

  /// Exports all entries and settings as formatted JSON.
  String exportJson() => ExportFormatter.toJsonString(
        entries: _allEntries,
        settings: _settings,
        exportedAt: now,
      );

  /// Exports all entries as RFC 4180 CSV.
  String exportCsv() => ExportFormatter.toCsvString(_allEntries);

  /// Imports entries from a previously exported JSON payload.
  Future<int> importJsonBackup(String rawJson) async {
    final parsed = ExportFormatter.parseJsonEntries(rawJson);
    if (parsed.isEmpty) return 0;
    final insertedCount = await waterRepository.insertEntries(parsed);
    _lastUndo = null;
    await _reloadState();
    await _syncReminders();
    notifyListeners();
    return insertedCount;
  }

  /// Returns all logged entries for calendar [day], newest first.
  List<WaterEntry> entriesForDay(DateTime day) {
    final key = HydraDateUtils.dayKey(day);
    return _entriesByDay[key] ?? const [];
  }

  /// Returns aggregated [DailySummary] for calendar [day].
  DailySummary summaryForDay(DateTime day) {
    final normalized = HydraDateUtils.startOfDay(day);
    final key = HydraDateUtils.dayKey(normalized);
    return DailySummary(
      date: normalized,
      totalMl: _dailyTotals[key] ?? 0,
      goalMl: _settings.dailyGoalMl,
      entryCount: _dailyCounts[key] ?? 0,
    );
  }

  Future<void> _reloadState() async {
    _settings = await settingsRepository.loadSettings();
    _allEntries = await waterRepository.getAllEntries();
    _recomputeProjections();
  }

  void _recomputeProjections() {
    final totals = <String, int>{};
    final counts = <String, int>{};
    final byDay = <String, List<WaterEntry>>{};

    for (final entry in _allEntries) {
      final key = HydraDateUtils.dayKey(entry.timestamp);
      totals[key] = (totals[key] ?? 0) + entry.amountMl;
      counts[key] = (counts[key] ?? 0) + 1;
      (byDay[key] ??= <WaterEntry>[]).add(entry);
    }

    _dailyTotals = Map.unmodifiable(totals);
    _dailyCounts = Map.unmodifiable(counts);
    _entriesByDay = {
      for (final e in byDay.entries) e.key: List.unmodifiable(e.value),
    };

    final currentNow = now;
    _streakStats = StreakCalculator.calculate(
      dailyTotals: _dailyTotals,
      goalMl: _settings.dailyGoalMl,
      now: currentNow,
    );
    _patterns = PatternCalculator.computeAll(
      entries: _allEntries,
      goalMl: _settings.dailyGoalMl,
      now: currentNow,
    );
  }

  Future<void> _syncReminders() async {
    final latestTime = _allEntries.isEmpty ? null : _allEntries.first.timestamp;
    final plan = ReminderCalculator.computePlan(
      settings: _settings,
      lastEntryTime: latestTime,
      now: now,
    );
    _lastAppliedPlan = plan;
    if (!plan.remindersEnabled && plan.inactivityTriggerAt == null) {
      await notificationClient.cancelAll();
    } else {
      await notificationClient.applyPlan(plan);
    }
  }
}
