import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/date_utils.dart';

/// Computes 7-day, 30-day, hourly, and trend hydration analytics.
abstract final class PatternCalculator {
  /// Builds an ordered [days]-long list of [DailySummary] ending on [endDate].
  static List<DailySummary> buildDailySeries({
    required Map<String, int> dailyTotals,
    required Map<String, int> dailyCounts,
    required int goalMl,
    required DateTime endDate,
    required int days,
  }) {
    final dates = HydraDateUtils.daysEndingAt(endDate, days);
    return dates
        .map((date) {
          final key = HydraDateUtils.dayKey(date);
          return DailySummary(
            date: date,
            totalMl: dailyTotals[key] ?? 0,
            goalMl: goalMl,
            entryCount: dailyCounts[key] ?? 0,
          );
        })
        .toList(growable: false);
  }

  /// Summarizes totals, daily average, goal-met count, and best day for [series].
  static PeriodStats computePeriodStats(List<DailySummary> series) {
    if (series.isEmpty) {
      return const PeriodStats(
        daysCount: 0,
        totalMl: 0,
        averageDailyMl: 0,
        daysMet: 0,
      );
    }

    var totalMl = 0;
    var daysMet = 0;
    DailySummary? bestDay;

    for (final day in series) {
      totalMl += day.totalMl;
      if (day.isGoalMet) daysMet++;
      if (day.totalMl > 0 &&
          (bestDay == null || day.totalMl > bestDay.totalMl)) {
        bestDay = day;
      }
    }

    return PeriodStats(
      daysCount: series.length,
      totalMl: totalMl,
      averageDailyMl: totalMl / series.length,
      daysMet: daysMet,
      bestDay: bestDay,
    );
  }

  /// Compares the recent half of [series] against the earlier half.
  ///
  /// A change of at least 50 ml/day (or 5% when baseline > 0) classifies
  /// the trend as [TrendDirection.up] or [TrendDirection.down].
  static HydrationTrend computeTrend(List<DailySummary> series) {
    if (series.length < 2) return HydrationTrend.flat;
    final splitIndex = series.length ~/ 2;
    final previous = series.sublist(0, splitIndex);
    final recent = series.sublist(splitIndex);

    final prevAvg = _average(previous);
    final recentAvg = _average(recent);
    if (prevAvg == 0 && recentAvg == 0) {
      return HydrationTrend.flat;
    }

    final deltaMl = recentAvg - prevAvg;
    final deltaPercent = prevAvg > 0
        ? (deltaMl / prevAvg) * 100
        : (recentAvg > 0 ? 100.0 : 0.0);

    final significant = deltaMl.abs() >= 50 ||
        (prevAvg > 0 && (deltaMl.abs() / prevAvg) >= 0.05);

    final direction = !significant
        ? TrendDirection.steady
        : (deltaMl > 0 ? TrendDirection.up : TrendDirection.down);

    return HydrationTrend(
      direction: direction,
      recentAverageMl: recentAvg,
      previousAverageMl: prevAvg,
      deltaMl: deltaMl,
      deltaPercent: deltaPercent,
    );
  }

  static double _average(List<DailySummary> items) {
    if (items.isEmpty) return 0;
    final sum = items.fold<int>(0, (acc, d) => acc + d.totalMl);
    return sum / items.length;
  }

  /// Computes average intake for each hour of the day (`0..23`).
  ///
  /// When [entries] spans `D` distinct logged days, each hour's average equals
  /// `totalMlInHour / D`, reflecting typical daily distribution across hours.
  static List<HourlyAverage> computeHourlyAverages(List<WaterEntry> entries) {
    final totals = List<int>.filled(24, 0);
    final counts = List<int>.filled(24, 0);
    final distinctDays = <String>{};

    for (final entry in entries) {
      final h = entry.timestamp.hour;
      totals[h] += entry.amountMl;
      counts[h] += 1;
      distinctDays.add(HydraDateUtils.dayKey(entry.timestamp));
    }

    final divisor = distinctDays.isEmpty ? 1 : distinctDays.length;
    return List<HourlyAverage>.generate(24, (hour) {
      return HourlyAverage(
        hour: hour,
        averageMl: totals[hour] / divisor,
        totalMl: totals[hour],
        entryCount: counts[hour],
      );
    }, growable: false);
  }

  /// Computes the complete [HydrationPatterns] snapshot from all [entries].
  static HydrationPatterns computeAll({
    required List<WaterEntry> entries,
    required int goalMl,
    DateTime? now,
  }) {
    final anchor = HydraDateUtils.startOfDay(now ?? DateTime.now());
    final dailyTotals = <String, int>{};
    final dailyCounts = <String, int>{};

    for (final entry in entries) {
      final key = HydraDateUtils.dayKey(entry.timestamp);
      dailyTotals[key] = (dailyTotals[key] ?? 0) + entry.amountMl;
      dailyCounts[key] = (dailyCounts[key] ?? 0) + 1;
    }

    final sevenDaySeries = buildDailySeries(
      dailyTotals: dailyTotals,
      dailyCounts: dailyCounts,
      goalMl: goalMl,
      endDate: anchor,
      days: 7,
    );
    final thirtyDaySeries = buildDailySeries(
      dailyTotals: dailyTotals,
      dailyCounts: dailyCounts,
      goalMl: goalMl,
      endDate: anchor,
      days: 30,
    );

    DailySummary? allTimeBestDay;
    for (final item in dailyTotals.entries) {
      if (item.value <= 0) continue;
      if (allTimeBestDay == null || item.value > allTimeBestDay.totalMl) {
        allTimeBestDay = DailySummary(
          date: HydraDateUtils.parseDayKey(item.key),
          totalMl: item.value,
          goalMl: goalMl,
          entryCount: dailyCounts[item.key] ?? 0,
        );
      }
    }

    return HydrationPatterns(
      sevenDay: computePeriodStats(sevenDaySeries),
      thirtyDay: computePeriodStats(thirtyDaySeries),
      sevenDayTrend: computeTrend(sevenDaySeries),
      thirtyDayTrend: computeTrend(thirtyDaySeries),
      weeklySeries: sevenDaySeries,
      hourlyAverages: computeHourlyAverages(entries),
      allTimeBestDay: allTimeBestDay,
    );
  }
}
