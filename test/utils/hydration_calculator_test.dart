import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/utils/hydration_calculator.dart';

void main() {
  group('HydraCalculator', () {
    test('recommendedGoalFromWeight uses 35 ml/kg rounded to nearest 50 ml', () {
      expect(HydraCalculator.recommendedGoalFromWeight(70), 2450);
      expect(HydraCalculator.recommendedGoalFromWeight(60), 2100);
      expect(HydraCalculator.recommendedGoalFromWeight(25), 1200); // clamped min
      expect(HydraCalculator.recommendedGoalFromWeight(200), 5000); // clamped max
    });

    test('completionTier classifies progress accurately', () {
      final day = DateTime(2026, 11, 26);
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 0, goalMl: 2000),
        ),
        CompletionTier.empty,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 500, goalMl: 2000),
        ),
        CompletionTier.low,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 1200, goalMl: 2000),
        ),
        CompletionTier.mid,
      );
      expect(
        HydraCalculator.completionTier(
          DailySummary(date: day, totalMl: 1800, goalMl: 2000),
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

    test('statusText reports remaining, exact met, and overflow', () {
      final day = DateTime(2026, 11, 26);
      expect(
        HydraCalculator.statusText(
          DailySummary(date: day, totalMl: 1500, goalMl: 2000),
        ),
        '500 ml to go',
      );
      expect(
        HydraCalculator.statusText(
          DailySummary(date: day, totalMl: 2000, goalMl: 2000),
        ),
        'Daily goal met!',
      );
      expect(
        HydraCalculator.statusText(
          DailySummary(date: day, totalMl: 2350, goalMl: 2000),
        ),
        'Goal met • +350 ml extra',
      );
    });

    test('formatMl and formatCompactVolume format numbers cleanly', () {
      expect(HydraCalculator.formatMl(2000), '2,000 ml');
      expect(HydraCalculator.formatCompactVolume(750), '750 ml');
      expect(HydraCalculator.formatCompactVolume(2160), '2.2 L');
    });
  });
}
