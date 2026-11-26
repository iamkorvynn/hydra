import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator', () {
    final now = DateTime(2026, 11, 26, 18, 0);

    test('returns zeroed patterns when entries list is empty', () {
      final patterns = PatternCalculator.computeAll(
        entries: const [],
        goalMl: 2000,
        now: now,
      );
      expect(patterns.sevenDay.totalMl, 0);
      expect(patterns.sevenDay.averageDailyMl, 0);
      expect(patterns.sevenDay.bestDay, isNull);
      expect(patterns.thirtyDay.totalMl, 0);
      expect(patterns.sevenDayTrend.direction, TrendDirection.steady);
      expect(patterns.thirtyDayTrend.direction, TrendDirection.steady);
      expect(patterns.weeklySeries, hasLength(7));
      expect(patterns.hourlyAverages, hasLength(24));
      expect(patterns.allTimeBestDay, isNull);
    });

    test('computes 7-day, 30-day, best day, and upward trend', () {
      final entries = [
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 20, 9)),
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 21, 9)),
        WaterEntry(amountMl: 2000, timestamp: DateTime(2026, 11, 24, 10)),
        WaterEntry(amountMl: 2500, timestamp: DateTime(2026, 11, 25, 11)),
        WaterEntry(amountMl: 2200, timestamp: DateTime(2026, 11, 26, 14)),
      ];
      final patterns = PatternCalculator.computeAll(
        entries: entries,
        goalMl: 2000,
        now: now,
      );
      expect(patterns.sevenDay.totalMl, 7700);
      expect(patterns.sevenDay.averageDailyMl, closeTo(1100, 0.01));
      expect(patterns.sevenDay.daysMet, 3);
      expect(patterns.sevenDay.bestDay?.totalMl, 2500);
      expect(patterns.sevenDayTrend.direction, TrendDirection.up);
      expect(patterns.allTimeBestDay?.date, DateTime(2026, 11, 25));
    });

    test('computes downward trend when recent days drop significantly', () {
      final entries = [
        WaterEntry(amountMl: 2400, timestamp: DateTime(2026, 11, 20, 9)),
        WaterEntry(amountMl: 2400, timestamp: DateTime(2026, 11, 21, 9)),
        WaterEntry(amountMl: 2400, timestamp: DateTime(2026, 11, 22, 9)),
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 26, 9)),
      ];
      final patterns = PatternCalculator.computeAll(
        entries: entries,
        goalMl: 2000,
        now: now,
      );
      expect(patterns.sevenDayTrend.direction, TrendDirection.down);
      expect(patterns.sevenDayTrend.deltaMl, lessThan(0));
    });

    test('computes hourly averages across distinct logged days', () {
      final entries = [
        WaterEntry(amountMl: 300, timestamp: DateTime(2026, 11, 25, 8, 15)),
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 26, 8, 45)),
        WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 26, 14, 0)),
      ];
      final hourly = PatternCalculator.computeHourlyAverages(entries);
      expect(hourly[8].totalMl, 800);
      expect(hourly[8].entryCount, 2);
      expect(hourly[8].averageMl, closeTo(400, 0.01));
      expect(hourly[14].averageMl, closeTo(100, 0.01));
      expect(hourly[3].averageMl, 0);
    });
  });
}
