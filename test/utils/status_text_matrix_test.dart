import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/utils/hydration_calculator.dart';

void main() {
  group('HydraCalculator statusText & remainingGlasses matrix', () {
    final day = DateTime(2026, 11, 26);

    const cases = <(int, int, String)>[
      (0, 8, '2,000 ml to go'),
      (250, 7, '1,750 ml to go'),
      (1751, 1, '249 ml to go'),
      (1999, 1, '1 ml to go'),
      (2000, 0, 'Daily goal met!'),
      (2250, 0, 'Goal met • +250 ml extra'),
    ];

    for (final (totalMl, glasses, expectedText) in cases) {
      test('formats $totalMl/2000 ml as "$expectedText" ($glasses glasses)', () {
        final summary = DailySummary(date: day, totalMl: totalMl, goalMl: 2000);
        expect(HydraCalculator.statusText(summary), expectedText);
        expect(HydraCalculator.remainingGlasses(summary), glasses);
      });
    }

    test('formatStreakText handles singular and plural counts', () {
      expect(HydraCalculator.formatStreakText(0), '0 days');
      expect(HydraCalculator.formatStreakText(1), '1 day');
      expect(HydraCalculator.formatStreakText(12), '12 days');
    });
  });
}
