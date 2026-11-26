import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Persistent user configuration for goals, reminders, and appearance.
@immutable
class HydraSettings {
  const HydraSettings({
    this.dailyGoalMl = defaultDailyGoalMl,
    this.bodyWeightKg,
    this.remindersEnabled = true,
    this.reminderIntervalMinutes = defaultReminderIntervalMinutes,
    this.reminderStartMinutes = defaultReminderStartMinutes,
    this.reminderEndMinutes = defaultReminderEndMinutes,
    this.inactivityReminderEnabled = false,
    this.inactivityHours = defaultInactivityHours,
    this.themeMode = ThemeMode.system,
    this.quickAddPresets = defaultQuickAddPresets,
  });

  static const int defaultDailyGoalMl = 2000;
  static const int defaultReminderIntervalMinutes = 120;
  static const int defaultReminderStartMinutes = 8 * 60;
  static const int defaultReminderEndMinutes = 22 * 60;
  static const int defaultInactivityHours = 3;
  static const List<int> defaultQuickAddPresets = [100, 200, 250, 330, 500];

  /// Target daily water intake in milliliters.
  final int dailyGoalMl;

  /// Optional body weight in kg used to compute a suggested daily goal.
  final double? bodyWeightKg;

  /// Whether recurring waking-hour hydration reminders are active.
  final bool remindersEnabled;

  /// Interval between recurring reminders in minutes.
  final int reminderIntervalMinutes;

  /// Start of waking-hour reminder window (minutes since midnight).
  final int reminderStartMinutes;

  /// End of waking-hour reminder window (minutes since midnight).
  final int reminderEndMinutes;

  /// Whether to send a nudge if no water was logged for [inactivityHours].
  final bool inactivityReminderEnabled;

  /// Number of hours without a log before firing an inactivity reminder.
  final int inactivityHours;

  /// Preferred Material theme mode.
  final ThemeMode themeMode;

  /// Ordered quick-add button volumes in milliliters.
  final List<int> quickAddPresets;

  /// Returns a copy with updated fields.
  HydraSettings copyWith({
    int? dailyGoalMl,
    double? bodyWeightKg,
    bool clearBodyWeight = false,
    bool? remindersEnabled,
    int? reminderIntervalMinutes,
    int? reminderStartMinutes,
    int? reminderEndMinutes,
    bool? inactivityReminderEnabled,
    int? inactivityHours,
    ThemeMode? themeMode,
    List<int>? quickAddPresets,
  }) {
    return HydraSettings(
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      bodyWeightKg:
          clearBodyWeight ? null : (bodyWeightKg ?? this.bodyWeightKg),
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderIntervalMinutes:
          reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      reminderStartMinutes: reminderStartMinutes ?? this.reminderStartMinutes,
      reminderEndMinutes: reminderEndMinutes ?? this.reminderEndMinutes,
      inactivityReminderEnabled:
          inactivityReminderEnabled ?? this.inactivityReminderEnabled,
      inactivityHours: inactivityHours ?? this.inactivityHours,
      themeMode: themeMode ?? this.themeMode,
      quickAddPresets: quickAddPresets ?? this.quickAddPresets,
    );
  }

  /// Serializes settings into string key-value pairs for SQLite storage.
  Map<String, String> toStorageMap() {
    return {
      'daily_goal_ml': dailyGoalMl.toString(),
      if (bodyWeightKg != null) 'body_weight_kg': bodyWeightKg.toString(),
      'reminders_enabled': remindersEnabled.toString(),
      'reminder_interval_minutes': reminderIntervalMinutes.toString(),
      'reminder_start_minutes': reminderStartMinutes.toString(),
      'reminder_end_minutes': reminderEndMinutes.toString(),
      'inactivity_reminder_enabled': inactivityReminderEnabled.toString(),
      'inactivity_hours': inactivityHours.toString(),
      'theme_mode': themeMode.name,
      'quick_add_presets': quickAddPresets.join(','),
    };
  }

  /// Reconstructs settings from stored string key-value pairs.
  factory HydraSettings.fromStorageMap(Map<String, String> map) {
    final presetsRaw = map['quick_add_presets'];
    final parsedPresets = presetsRaw == null || presetsRaw.trim().isEmpty
        ? defaultQuickAddPresets
        : presetsRaw
            .split(',')
            .map((part) => int.tryParse(part.trim()))
            .whereType<int>()
            .where((v) => v > 0)
            .toList(growable: false);

    return HydraSettings(
      dailyGoalMl:
          int.tryParse(map['daily_goal_ml'] ?? '') ?? defaultDailyGoalMl,
      bodyWeightKg: double.tryParse(map['body_weight_kg'] ?? ''),
      remindersEnabled:
          (map['reminders_enabled'] ?? 'true').toLowerCase() == 'true',
      reminderIntervalMinutes:
          int.tryParse(map['reminder_interval_minutes'] ?? '') ??
              defaultReminderIntervalMinutes,
      reminderStartMinutes:
          int.tryParse(map['reminder_start_minutes'] ?? '') ??
              defaultReminderStartMinutes,
      reminderEndMinutes: int.tryParse(map['reminder_end_minutes'] ?? '') ??
          defaultReminderEndMinutes,
      inactivityReminderEnabled:
          (map['inactivity_reminder_enabled'] ?? 'false').toLowerCase() ==
              'true',
      inactivityHours:
          int.tryParse(map['inactivity_hours'] ?? '') ?? defaultInactivityHours,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == map['theme_mode'],
        orElse: () => ThemeMode.system,
      ),
      quickAddPresets:
          parsedPresets.isEmpty ? defaultQuickAddPresets : parsedPresets,
    );
  }

  /// Serializes settings for JSON export.
  Map<String, Object?> toJson() => {
        'dailyGoalMl': dailyGoalMl,
        if (bodyWeightKg != null) 'bodyWeightKg': bodyWeightKg,
        'remindersEnabled': remindersEnabled,
        'reminderIntervalMinutes': reminderIntervalMinutes,
        'reminderStartMinutes': reminderStartMinutes,
        'reminderEndMinutes': reminderEndMinutes,
        'inactivityReminderEnabled': inactivityReminderEnabled,
        'inactivityHours': inactivityHours,
        'themeMode': themeMode.name,
        'quickAddPresets': quickAddPresets,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HydraSettings &&
        other.dailyGoalMl == dailyGoalMl &&
        other.bodyWeightKg == bodyWeightKg &&
        other.remindersEnabled == remindersEnabled &&
        other.reminderIntervalMinutes == reminderIntervalMinutes &&
        other.reminderStartMinutes == reminderStartMinutes &&
        other.reminderEndMinutes == reminderEndMinutes &&
        other.inactivityReminderEnabled == inactivityReminderEnabled &&
        other.inactivityHours == inactivityHours &&
        other.themeMode == themeMode &&
        listEquals(other.quickAddPresets, quickAddPresets);
  }

  @override
  int get hashCode => Object.hash(
        dailyGoalMl,
        bodyWeightKg,
        remindersEnabled,
        reminderIntervalMinutes,
        reminderStartMinutes,
        reminderEndMinutes,
        inactivityReminderEnabled,
        inactivityHours,
        themeMode,
        Object.hashAll(quickAddPresets),
      );
}
