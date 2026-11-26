import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';

void main() {
  group('HydrationPatterns edge cases', () {
    test('HydrationTrend inequality reflects direction or delta changes', () {
      const up = HydrationTrend(
        direction: TrendDirection.up,
        recentAverageMl: 2000,
        previousAverageMl: 1500,
        deltaMl: 500,
        deltaPercent: 33.3,
      );
      const down = HydrationTrend(
        direction: TrendDirection.down,
        recentAverageMl: 1500,
        previousAverageMl: 2000,
        deltaMl: -500,
        deltaPercent: -25.0,
      );
      expect(up, isNot(equals(down)));
      expect(up.hashCode, isNot(equals(down.hashCode)));
    });

    test('HydrationPatterns exposes weeklySeries and hourlyAverages lengths', () {
      final patterns = HydrationPatterns(
        sevenDay: const PeriodStats(
          daysCount: 7,
          totalMl: 0,
          averageDailyMl: 0,
          daysMet: 0,
        ),
        thirtyDay: const PeriodStats(
          daysCount: 30,
          totalMl: 0,
          averageDailyMl: 0,
          daysMet: 0,
        ),
        sevenDayTrend: HydrationTrend.flat,
        thirtyDayTrend: HydrationTrend.flat,
        weeklySeries: [
          DailySummary(date: DateTime(2026, 11, 26), totalMl: 0, goalMl: 2000),
        ],
        hourlyAverages: const [
          HourlyAverage(hour: 0, averageMl: 0, totalMl: 0, entryCount: 0),
        ],
      );
      expect(patterns.weeklySeries, hasLength(1));
      expect(patterns.hourlyAverages, hasLength(1));
      expect(patterns.allTimeBestDay, isNull);
    });
  });
}
