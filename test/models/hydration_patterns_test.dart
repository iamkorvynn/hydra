import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';

void main() {
  group('HydrationPatterns models', () {
    test('HydrationTrend flat constant has steady direction and zeroes', () {
      expect(HydrationTrend.flat.direction, TrendDirection.steady);
      expect(HydrationTrend.flat.deltaMl, 0);
      expect(HydrationTrend.flat.deltaPercent, 0);
    });

    test('PeriodStats and HourlyAverage value equality works', () {
      final day = DailySummary(
        date: DateTime(2026, 11, 26),
        totalMl: 2200,
        goalMl: 2000,
      );
      final s1 = PeriodStats(
        daysCount: 7,
        totalMl: 14000,
        averageDailyMl: 2000,
        daysMet: 5,
        bestDay: day,
      );
      final s2 = PeriodStats(
        daysCount: 7,
        totalMl: 14000,
        averageDailyMl: 2000,
        daysMet: 5,
        bestDay: day,
      );
      expect(s1, s2);
      expect(s1.hashCode, s2.hashCode);

      const h1 = HourlyAverage(
        hour: 9,
        averageMl: 250,
        totalMl: 1750,
        entryCount: 7,
      );
      const h2 = HourlyAverage(
        hour: 9,
        averageMl: 250,
        totalMl: 1750,
        entryCount: 7,
      );
      expect(h1, h2);
      expect(h1.hashCode, h2.hashCode);
    });
  });
}
