import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils dayKey 12-month matrix', () {
    for (var month = 1; month <= 12; month++) {
      test('round-trips month $month day 9 and day 28', () {
        final d1 = DateTime(2026, month, 9, 21, 15);
        final d2 = DateTime(2026, month, 28, 6, 45);
        expect(HydraDateUtils.parseDayKey(HydraDateUtils.dayKey(d1)),
            DateTime(2026, month, 9));
        expect(HydraDateUtils.parseDayKey(HydraDateUtils.dayKey(d2)),
            DateTime(2026, month, 28));
      });
    }
  });
}
