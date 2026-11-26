import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator weekly series', () {
    test('builds 7-day zero-filled series ending at anchor date', () {
      final series = PatternCalculator.buildDailySeries(
        dailyTotals: const {'2026-11-24': 1500, '2026-11-26': 2200},
        dailyCounts: const {'2026-11-24': 3, '2026-11-26': 5},
        goalMl: 2000,
        endDate: DateTime(2026, 11, 26),
        days: 7,
      );
      expect(series, hasLength(7));
      expect(series.first.date, DateTime(2026, 11, 20));
      expect(series.first.totalMl, 0);
      expect(series[4].totalMl, 1500);
      expect(series[4].entryCount, 3);
      expect(series.last.totalMl, 2200);
      expect(series.last.isGoalMet, isTrue);
    });

    test('computePeriodStats returns null bestDay when all days are zero', () {
      final series = PatternCalculator.buildDailySeries(
        dailyTotals: const {},
        dailyCounts: const {},
        goalMl: 2000,
        endDate: DateTime(2026, 11, 26),
        days: 7,
      );
      final stats = PatternCalculator.computePeriodStats(series);
      expect(stats.totalMl, 0);
      expect(stats.averageDailyMl, 0);
      expect(stats.daysMet, 0);
      expect(stats.bestDay, isNull);
    });
  });
}
