import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils relativeDayLabel matrix', () {
    final now = DateTime(2026, 11, 26, 14, 0);

    test('returns Today for same calendar date at any hour', () {
      expect(HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 26, 0), now), 'Today');
      expect(HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 26, 23, 59), now), 'Today');
    });

    test('returns Yesterday for previous calendar date', () {
      expect(
        HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 25, 23), now),
        'Yesterday',
      );
    });

    for (final offset in [2, 5, 14, 30, 365]) {
      test('formats date $offset days ago without Today/Yesterday', () {
        final d = DateTime(now.year, now.month, now.day - offset);
        final label = HydraDateUtils.relativeDayLabel(d, now);
        expect(label, isNot('Today'));
        expect(label, isNot('Yesterday'));
        expect(label, isNotEmpty);
      });
    }
  });
}
