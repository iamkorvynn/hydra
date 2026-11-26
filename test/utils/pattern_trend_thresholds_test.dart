import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/utils/pattern_calculator.dart';

void main() {
  group('PatternCalculator trend thresholds', () {
    List<DailySummary> makeSeries(List<int> totals) => List.generate(
          totals.length,
          (i) => DailySummary(
            date: DateTime(2026, 11, 1 + i),
            totalMl: totals[i],
            goalMl: 2000,
          ),
        );

    test('detects upward trend when recent half increases >= 50 ml/day', () {
      final trend = PatternCalculator.computeTrend(
        makeSeries([1000, 1000, 1000, 1100, 1100, 1100]),
      );
      expect(trend.direction, TrendDirection.up);
      expect(trend.deltaMl, 100);
    });

    test('detects downward trend when recent half drops >= 50 ml/day', () {
      final trend = PatternCalculator.computeTrend(
        makeSeries([2000, 2000, 2000, 1800, 1800, 1800]),
      );
      expect(trend.direction, TrendDirection.down);
      expect(trend.deltaMl, -200);
    });

    test('reports steady when both deltaMl < 50 and ratio < 5%', () {
      final trend = PatternCalculator.computeTrend(
        makeSeries([2000, 2000, 2000, 2030, 2030, 2030]),
      );
      expect(trend.direction, TrendDirection.steady);
    });

    test('handles zero baseline with positive recent intake', () {
      final trend = PatternCalculator.computeTrend(
        makeSeries([0, 0, 0, 500, 500, 500]),
      );
      expect(trend.direction, TrendDirection.up);
      expect(trend.deltaPercent, 100.0);
    });
  });
}
