import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';

void main() {
  group('DailySummary progress ratio matrix', () {
    final day = DateTime(2026, 11, 26);
    const cases = <(int, int, double, int)>[
      (0, 2000, 0.0, 2000),
      (500, 2000, 0.25, 1500),
      (1000, 2000, 0.50, 1000),
      (1500, 2000, 0.75, 500),
      (2000, 2000, 1.0, 0),
    ];

    for (final (total, goal, ratio, remaining) in cases) {
      test('$total/$goal gives ratio=$ratio and remaining=$remaining', () {
        final s = DailySummary(date: day, totalMl: total, goalMl: goal);
        expect(s.progressRatio, closeTo(ratio, 0.0001));
        expect(s.remainingMl, remaining);
      });
    }
  });
}
