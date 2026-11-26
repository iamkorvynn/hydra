import 'package:flutter/foundation.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/reminder_calculator.dart';

/// Evaluates whether today's intake is keeping pace with waking hours.
@immutable
class HydrationPace {
  const HydrationPace({
    required this.expectedByNowMl,
    required this.actualMl,
    required this.isOnTrack,
    required this.label,
  });

  final int expectedByNowMl;
  final int actualMl;
  final bool isOnTrack;
  final String label;

  /// Positive when ahead of schedule, negative when behind.
  int get deltaMl => actualMl - expectedByNowMl;
}

/// Pure, deterministic hydration insights and schedule helpers.
abstract final class HydrationInsights {
  /// Computes expected intake up to [now] based on waking hours in [settings].
  static HydrationPace evaluatePace({
    required DailySummary todaySummary,
    required HydraSettings settings,
    required DateTime now,
  }) {
    if (todaySummary.isGoalMet) {
      return HydrationPace(
        expectedByNowMl: todaySummary.goalMl,
        actualMl: todaySummary.totalMl,
        isOnTrack: true,
        label: 'Goal achieved for today',
      );
    }

    final start = settings.reminderStartMinutes;
    final end = settings.reminderEndMinutes;
    final nowMinutes = now.hour * 60 + now.minute;

    if (end <= start || nowMinutes <= start) {
      return HydrationPace(
        expectedByNowMl: 0,
        actualMl: todaySummary.totalMl,
        isOnTrack: true,
        label: 'Ready for your first glass',
      );
    }

    final elapsedFraction =
        ((nowMinutes - start) / (end - start)).clamp(0.0, 1.0);
    final expected = (todaySummary.goalMl * elapsedFraction).round();
    final onTrack = todaySummary.totalMl >= (expected * 0.85).round();

    return HydrationPace(
      expectedByNowMl: expected,
      actualMl: todaySummary.totalMl,
      isOnTrack: onTrack,
      label: onTrack
          ? 'On track with your daily pace'
          : 'Slightly behind pace — grab a sip',
    );
  }

  /// Returns the next scheduled daily reminder timestamp at or after [now].
  static DateTime? nextReminderTime({
    required HydraSettings settings,
    required DateTime now,
  }) {
    final plan = ReminderCalculator.computePlan(settings: settings, now: now);
    if (!plan.remindersEnabled || plan.dailySlots.isEmpty) {
      return null;
    }

    for (final slot in plan.dailySlots) {
      final candidate = DateTime(
        now.year,
        now.month,
        now.day,
        slot.hour,
        slot.minute,
      );
      if (candidate.isAfter(now)) {
        return candidate;
      }
    }

    final first = plan.dailySlots.first;
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      first.hour,
      first.minute,
    );
  }

  /// Returns a celebratory milestone label for notable streak lengths.
  static String? streakMilestoneLabel(int currentStreak) {
    if (currentStreak >= 30) return '30+ day hydration master!';
    if (currentStreak >= 14) return '2-week streak!';
    if (currentStreak >= 7) return '7-day streak!';
    if (currentStreak >= 3) return '$currentStreak-day streak!';
    return null;
  }

  /// Returns up to [limit] highest-intake days from [entries], descending.
  static List<DailySummary> topBestDays(
    List<WaterEntry> entries, {
    required int goalMl,
    int limit = 5,
  }) {
    if (entries.isEmpty || limit <= 0) return const [];

    final totals = <String, int>{};
    final counts = <String, int>{};
    for (final entry in entries) {
      final key = HydraDateUtils.dayKey(entry.timestamp);
      totals[key] = (totals[key] ?? 0) + entry.amountMl;
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final summaries = totals.entries
        .map(
          (e) => DailySummary(
            date: HydraDateUtils.parseDayKey(e.key),
            totalMl: e.value,
            goalMl: goalMl,
            entryCount: counts[e.key] ?? 0,
          ),
        )
        .toList();

    summaries.sort((a, b) {
      final cmp = b.totalMl.compareTo(a.totalMl);
      if (cmp != 0) return cmp;
      return b.date.compareTo(a.date);
    });

    return summaries.take(limit).toList(growable: false);
  }
}
