import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils formatting', () {
    test('isSameDay compares year, month, and day ignoring time', () {
      expect(
        HydraDateUtils.isSameDay(
          DateTime(2026, 11, 26, 0, 1),
          DateTime(2026, 11, 26, 23, 59),
        ),
        isTrue,
      );
      expect(
        HydraDateUtils.isSameDay(
          DateTime(2026, 11, 26),
          DateTime(2026, 11, 27),
        ),
        isFalse,
      );
    });

    test('formatMinutesOfDay clamps out-of-range values', () {
      expect(HydraDateUtils.formatMinutesOfDay(-10), contains('12:00'));
      expect(HydraDateUtils.formatMinutesOfDay(2000), contains('11:59'));
    });

    test('formatMonthYear and formatMonthDay produce readable strings', () {
      final dt = DateTime(2026, 11, 26, 15, 30);
      expect(HydraDateUtils.formatMonthYear(dt), 'November 2026');
      expect(HydraDateUtils.formatMonthDay(dt), contains('Nov'));
      expect(HydraDateUtils.formatShortWeekday(dt), 'Thu');
      expect(HydraDateUtils.formatTime(dt), isNotEmpty);
    });
  });
}
