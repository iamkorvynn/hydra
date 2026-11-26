import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator single-gap matrix', () {
    final now = DateTime(2026, 11, 26, 12);

    for (var gapOffset = 1; gapOffset <= 6; gapOffset++) {
      test('breaks streak accurately when day -$gapOffset is missed', () {
        final totals = <String, int>{};
        for (var d = 0; d < 7; d++) {
          if (d == gapOffset) {
            totals['2026-11-${26 - d}'] = 1500; // missed
          } else {
            totals['2026-11-${26 - d}'] = 2000;
          }
        }
        final stats = StreakCalculator.calculate(
          dailyTotals: totals,
          goalMl: 2000,
          now: now,
        );
        expect(stats.currentStreak, gapOffset);
        expect(stats.totalDaysMet, 6);
      });
    }
  });
}
