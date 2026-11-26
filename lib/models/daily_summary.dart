import 'package:flutter/foundation.dart';

/// Aggregated water intake metrics for a single calendar day.
@immutable
class DailySummary {
  const DailySummary({
    required this.date,
    required this.totalMl,
    required this.goalMl,
    this.entryCount = 0,
  });

  /// Local calendar date (year, month, day).
  final DateTime date;

  /// Total milliliters consumed on [date].
  final int totalMl;

  /// Daily target in milliliters.
  final int goalMl;

  /// Number of individual entries recorded on [date].
  final int entryCount;

  /// Unclamped progress ratio (`totalMl / goalMl`).
  double get progressRatio => goalMl > 0 ? totalMl / goalMl : 0.0;

  /// Clamped progress ratio in `[0.0, 1.0]` for visual gauges.
  double get clampedProgress => progressRatio.clamp(0.0, 1.0);

  /// Whether the daily hydration target was reached or exceeded.
  bool get isGoalMet => goalMl > 0 && totalMl >= goalMl;

  /// Milliliters remaining to reach [goalMl], or 0 once met.
  int get remainingMl => totalMl >= goalMl ? 0 : goalMl - totalMl;

  /// Milliliters consumed beyond [goalMl], or 0 if not yet met.
  int get overflowMl => totalMl > goalMl ? totalMl - goalMl : 0;

  /// Rounded completion percentage (can exceed 100%).
  int get percentage => (progressRatio * 100).round();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailySummary &&
        other.date.year == date.year &&
        other.date.month == date.month &&
        other.date.day == date.day &&
        other.totalMl == totalMl &&
        other.goalMl == goalMl &&
        other.entryCount == entryCount;
  }

  @override
  int get hashCode =>
      Object.hash(date.year, date.month, date.day, totalMl, goalMl, entryCount);
}
