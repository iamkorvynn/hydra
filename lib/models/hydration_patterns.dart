import 'package:flutter/foundation.dart';
import 'package:hydra/models/daily_summary.dart';

/// Direction of change in water intake over a time window.
enum TrendDirection { up, down, steady }

/// Trend comparison between the recent and prior halves of a period.
@immutable
class HydrationTrend {
  const HydrationTrend({
    required this.direction,
    required this.recentAverageMl,
    required this.previousAverageMl,
    required this.deltaMl,
    required this.deltaPercent,
  });

  static const HydrationTrend flat = HydrationTrend(
    direction: TrendDirection.steady,
    recentAverageMl: 0,
    previousAverageMl: 0,
    deltaMl: 0,
    deltaPercent: 0,
  );

  final TrendDirection direction;
  final double recentAverageMl;
  final double previousAverageMl;
  final double deltaMl;
  final double deltaPercent;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HydrationTrend &&
        other.direction == direction &&
        other.recentAverageMl == recentAverageMl &&
        other.previousAverageMl == previousAverageMl &&
        other.deltaMl == deltaMl &&
        other.deltaPercent == deltaPercent;
  }

  @override
  int get hashCode => Object.hash(
        direction,
        recentAverageMl,
        previousAverageMl,
        deltaMl,
        deltaPercent,
      );
}

/// Summary statistics over a fixed N-day window (e.g., 7 or 30 days).
@immutable
class PeriodStats {
  const PeriodStats({
    required this.daysCount,
    required this.totalMl,
    required this.averageDailyMl,
    required this.daysMet,
    this.bestDay,
  });

  final int daysCount;
  final int totalMl;
  final double averageDailyMl;
  final int daysMet;
  final DailySummary? bestDay;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PeriodStats &&
        other.daysCount == daysCount &&
        other.totalMl == totalMl &&
        other.averageDailyMl == averageDailyMl &&
        other.daysMet == daysMet &&
        other.bestDay == bestDay;
  }

  @override
  int get hashCode =>
      Object.hash(daysCount, totalMl, averageDailyMl, daysMet, bestDay);
}

/// Average intake for a single hour of the day (`0..23`).
@immutable
class HourlyAverage {
  const HourlyAverage({
    required this.hour,
    required this.averageMl,
    required this.totalMl,
    required this.entryCount,
  });

  final int hour;
  final double averageMl;
  final int totalMl;
  final int entryCount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HourlyAverage &&
        other.hour == hour &&
        other.averageMl == averageMl &&
        other.totalMl == totalMl &&
        other.entryCount == entryCount;
  }

  @override
  int get hashCode => Object.hash(hour, averageMl, totalMl, entryCount);
}

/// Full patterns snapshot displayed on the Patterns screen.
@immutable
class HydrationPatterns {
  const HydrationPatterns({
    required this.sevenDay,
    required this.thirtyDay,
    required this.sevenDayTrend,
    required this.thirtyDayTrend,
    required this.weeklySeries,
    required this.hourlyAverages,
    this.allTimeBestDay,
  });

  final PeriodStats sevenDay;
  final PeriodStats thirtyDay;
  final HydrationTrend sevenDayTrend;
  final HydrationTrend thirtyDayTrend;
  final List<DailySummary> weeklySeries;
  final List<HourlyAverage> hourlyAverages;
  final DailySummary? allTimeBestDay;
}
