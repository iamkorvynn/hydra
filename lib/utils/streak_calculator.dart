import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/utils/date_utils.dart';

/// Calculates current and longest hydration goal streaks from daily totals.
abstract final class StreakCalculator {
  /// Computes [StreakStats] given a map of `YYYY-MM-DD -> totalMl` and [goalMl].
  static StreakStats calculate({
    required Map<String, int> dailyTotals,
    required int goalMl,
    DateTime? now,
  }) {
    if (goalMl <= 0 || dailyTotals.isEmpty) {
      return StreakStats.empty;
    }

    final metDates = <DateTime>[];
    for (final entry in dailyTotals.entries) {
      if (entry.value >= goalMl) {
        metDates.add(HydraDateUtils.parseDayKey(entry.key));
      }
    }

    if (metDates.isEmpty) {
      return StreakStats.empty;
    }

    metDates.sort((a, b) => a.compareTo(b));
    final metKeys = metDates.map(HydraDateUtils.dayKey).toSet();

    // Calculate longest consecutive run across all met dates.
    int longestStreak = 1;
    DateTime longestStart = metDates.first;
    DateTime longestEnd = metDates.first;

    int runLength = 1;
    DateTime runStart = metDates.first;

    for (var i = 1; i < metDates.length; i++) {
      final prev = metDates[i - 1];
      final curr = metDates[i];
      final expectedNext = DateTime(prev.year, prev.month, prev.day + 1);
      if (HydraDateUtils.isSameDay(curr, expectedNext)) {
        runLength++;
      } else {
        runLength = 1;
        runStart = curr;
      }
      if (runLength >= longestStreak) {
        longestStreak = runLength;
        longestStart = runStart;
        longestEnd = curr;
      }
    }

    // Calculate current streak ending today (or yesterday if today isn't met yet).
    final anchorToday = HydraDateUtils.startOfDay(now ?? DateTime.now());
    final anchorYesterday = DateTime(
      anchorToday.year,
      anchorToday.month,
      anchorToday.day - 1,
    );

    DateTime? cursor;
    if (metKeys.contains(HydraDateUtils.dayKey(anchorToday))) {
      cursor = anchorToday;
    } else if (metKeys.contains(HydraDateUtils.dayKey(anchorYesterday))) {
      cursor = anchorYesterday;
    }

    int currentStreak = 0;
    while (cursor != null && metKeys.contains(HydraDateUtils.dayKey(cursor))) {
      currentStreak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    return StreakStats(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalDaysMet: metDates.length,
      lastMetDate: metDates.last,
      longestStreakStart: longestStart,
      longestStreakEnd: longestEnd,
    );
  }
}
