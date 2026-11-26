import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/utils/hydration_calculator.dart';

void main() {
  group('HydraCalculator edge cases', () {
    test('recommendedGoalFromWeight rounds half-steps cleanly to 50 ml', () {
      // 65 kg * 35 = 2275 -> rounds to 2300
      expect(HydraCalculator.recommendedGoalFromWeight(65), 2300);
      // 55 kg * 35 = 1925 -> rounds to 1950
      expect(HydraCalculator.recommendedGoalFromWeight(55), 1950);
    });

    test('completionTier boundary thresholds at 50%, 80%, and 100%', () {
      final day = DateTime(2026, 11, 26);
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 999, goalMl: 2000),
        ),
        CompletionTier.low,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 1000, goalMl: 2000),
        ),
        CompletionTier.mid,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 1599, goalMl: 2000),
        ),
        CompletionTier.mid,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 1600, goalMl: 2000),
        ),
        CompletionTier.near,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 2000, goalMl: 2000),
        ),
        CompletionTier.met,
      );
    });

    test('formatCompactVolume switches to liters at exactly 1000 ml', () {
      expect(HydraCalculator.formatCompactVolume(999), '999 ml');
      expect(HydraCalculator.formatCompactVolume(1000), '1.0 L');
    });
  });
}
