import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';

void main() {
  group('HourlyAverage matrix', () {
    for (final hour in [0, 6, 9, 12, 15, 18, 21, 23]) {
      test('stores metrics cleanly for hour $hour', () {
        final h = HourlyAverage(
          hour: hour,
          averageMl: hour * 15.0,
          totalMl: hour * 30,
          entryCount: 2,
        );
        expect(h.hour, hour);
        expect(h.averageMl, hour * 15.0);
        expect(h.totalMl, hour * 30);
        expect(h.entryCount, 2);
      });
    }
  });
}
