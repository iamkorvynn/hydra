import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/hydration_calculator.dart';

void main() {
  group('HydraCalculator weight goal matrix', () {
    const cases = <(double, int)>[
      (30, 1200),
      (40, 1400),
      (50, 1750),
      (60, 2100),
      (70, 2450),
      (80, 2800),
      (90, 3150),
      (100, 3500),
      (120, 4200),
      (160, 5000),
    ];

    for (final (weightKg, expectedMl) in cases) {
      test('recommends $expectedMl ml for $weightKg kg', () {
        expect(
          HydraCalculator.recommendedGoalFromWeight(weightKg),
          expectedMl,
        );
      });
    }
  });
}
