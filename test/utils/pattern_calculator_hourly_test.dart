import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator hourly and trend edge cases', () {
    test('computeTrend returns steady for < 2 days or tiny differences', () {
      expect(
        PatternCalculator.computeTrend([
          DailySummary(date: DateTime(2026, 11, 26), totalMl: 2000, goalMl: 2000),
        ]),
        HydrationTrend.flat,
      );

      final smallChange = PatternCalculator.computeTrend([
        DailySummary(date: DateTime(2026, 11, 23), totalMl: 2000, goalMl: 2000),
        DailySummary(date: DateTime(2026, 11, 24), totalMl: 2000, goalMl: 2000),
        DailySummary(date: DateTime(2026, 11, 25), totalMl: 2020, goalMl: 2000),
        DailySummary(date: DateTime(2026, 11, 26), totalMl: 2020, goalMl: 2000),
      ]);
      expect(smallChange.direction, TrendDirection.steady);
    });

    test('computeAll computes 30-day window accurately with older entries', () {
      final now = DateTime(2026, 11, 26, 12);
      final entries = [
        WaterEntry(amountMl: 3000, timestamp: DateTime(2026, 11, 1, 9)),
        WaterEntry(amountMl: 1000, timestamp: DateTime(2026, 10, 15, 9)), // >30d ago
        WaterEntry(amountMl: 2000, timestamp: DateTime(2026, 11, 26, 9)),
      ];
      final patterns = PatternCalculator.computeAll(
        entries: entries,
        goalMl: 2000,
        now: now,
      );
      expect(patterns.thirtyDay.totalMl, 5000);
      expect(patterns.sevenDay.totalMl, 2000);
      expect(patterns.allTimeBestDay?.totalMl, 3000);
    });

    test('computeHourlyAverages aggregates 24 bins even across midnight hours', () {
      final entries = [
        WaterEntry(amountMl: 150, timestamp: DateTime(2026, 11, 26, 0, 10)),
        WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 26, 23, 50)),
      ];
      final bins = PatternCalculator.computeHourlyAverages(entries);
      expect(bins, hasLength(24));
      expect(bins[0].totalMl, 150);
      expect(bins[23].totalMl, 250);
    });
  });
}
