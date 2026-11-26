import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator 24-hour distribution', () {
    test('populates all 24 hours accurately from evenly spread logs', () {
      final entries = List.generate(
        24,
        (h) => WaterEntry(
          amountMl: (h + 1) * 10,
          timestamp: DateTime(2026, 11, 26, h, 30),
        ),
      );
      final bins = PatternCalculator.computeHourlyAverages(entries);
      expect(bins, hasLength(24));
      for (var h = 0; h < 24; h++) {
        expect(bins[h].hour, h);
        expect(bins[h].totalMl, (h + 1) * 10);
        expect(bins[h].entryCount, 1);
        expect(bins[h].averageMl, closeTo((h + 1) * 10, 0.001));
      }
    });
  });
}
