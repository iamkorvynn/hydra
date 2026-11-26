import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/utils/hydration_calculator.dart';

void main() {
  group('HydraCalculator completionTier matrix', () {
    final day = DateTime(2026, 11, 26);
    const cases = <(int, CompletionTier)>[
      (0, CompletionTier.empty),
      (1, CompletionTier.low),
      (999, CompletionTier.low),
      (1000, CompletionTier.mid),
      (1599, CompletionTier.mid),
      (1600, CompletionTier.near),
      (1999, CompletionTier.near),
      (2000, CompletionTier.met),
      (3000, CompletionTier.met),
    ];

    for (final (totalMl, expectedTier) in cases) {
      test('maps $totalMl/2000 ml to $expectedTier', () {
        expect(
          HydraCalculator.completionTier(
            DailySummary(date: day, totalMl: totalMl, goalMl: 2000),
          ),
          expectedTier,
        );
      });
    }
  });
}
