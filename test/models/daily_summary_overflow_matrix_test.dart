import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';

void main() {
  group('DailySummary overflow matrix', () {
    final day = DateTime(2026, 11, 26);

    for (final extra in [0, 100, 250, 500, 1200]) {
      test('clamps visual progress to 1.0 when overflow is $extra ml', () {
        final s = DailySummary(
          date: day,
          totalMl: 2000 + extra,
          goalMl: 2000,
        );
        expect(s.isGoalMet, isTrue);
        expect(s.clampedProgress, 1.0);
        expect(s.overflowMl, extra);
        expect(s.remainingMl, 0);
      });
    }
  });
}
