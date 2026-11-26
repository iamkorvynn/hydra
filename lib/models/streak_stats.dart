import 'package:flutter/foundation.dart';

/// Summarizes consecutive goal-met streaks across the user's history.
@immutable
class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalDaysMet,
    this.lastMetDate,
    this.longestStreakStart,
    this.longestStreakEnd,
  });

  static const StreakStats empty = StreakStats(
    currentStreak: 0,
    longestStreak: 0,
    totalDaysMet: 0,
  );

  /// Consecutive days ending today (or yesterday if today is still in progress).
  final int currentStreak;

  /// Longest consecutive run of goal-met days ever achieved.
  final int longestStreak;

  /// Total number of distinct days on which the daily goal was met.
  final int totalDaysMet;

  /// Most recent date on which the daily goal was met.
  final DateTime? lastMetDate;

  /// First date of the longest streak, if any.
  final DateTime? longestStreakStart;

  /// Final date of the longest streak, if any.
  final DateTime? longestStreakEnd;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StreakStats &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.totalDaysMet == totalDaysMet &&
        other.lastMetDate == lastMetDate &&
        other.longestStreakStart == longestStreakStart &&
        other.longestStreakEnd == longestStreakEnd;
  }

  @override
  int get hashCode => Object.hash(
        currentStreak,
        longestStreak,
        totalDaysMet,
        lastMetDate,
        longestStreakStart,
        longestStreakEnd,
      );
}
