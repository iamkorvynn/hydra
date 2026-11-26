import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';

void main() {
  group('HydrationTrend direction matrix', () {
    for (final dir in TrendDirection.values) {
      test('preserves TrendDirection.${dir.name} and equality', () {
        final a = HydrationTrend(
          direction: dir,
          recentAverageMl: 1800,
          previousAverageMl: 1600,
          deltaMl: 200,
          deltaPercent: 12.5,
        );
        final b = HydrationTrend(
          direction: dir,
          recentAverageMl: 1800,
          previousAverageMl: 1600,
          deltaMl: 200,
          deltaPercent: 12.5,
        );
        expect(a, b);
        expect(a.hashCode, b.hashCode);
      });
    }
  });
}
