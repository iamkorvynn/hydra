import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator 30-day series & stats', () {
    test('computes 30-day total, average, and daysMet across month boundary', () {
      final now = DateTime(2026, 11, 26, 15);
      final entries = <WaterEntry>[];
      for (var offset = 0; offset < 15; offset++) {
        entries.add(
          WaterEntry(
            amountMl: 2000,
            timestamp: DateTime(2026, 11, 26 - offset, 12),
          ),
        );
      }

      final patterns = PatternCalculator.computeAll(
        entries: entries,
        goalMl: 2000,
        now: now,
      );
      expect(patterns.thirtyDay.daysCount, 30);
      expect(patterns.thirtyDay.totalMl, 30000);
      expect(patterns.thirtyDay.averageDailyMl, closeTo(1000, 0.01));
      expect(patterns.thirtyDay.daysMet, 15);
      expect(patterns.sevenDay.daysMet, 7);
      expect(patterns.sevenDay.averageDailyMl, closeTo(2000, 0.01));
    });
  });
}
