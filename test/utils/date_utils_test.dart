import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils', () {
    test('startOfDay and endOfDay normalize boundaries', () {
      final dt = DateTime(2026, 11, 26, 14, 23, 45);
      expect(HydraDateUtils.startOfDay(dt), DateTime(2026, 11, 26));
      expect(
        HydraDateUtils.endOfDay(dt),
        DateTime(2026, 11, 26, 23, 59, 59, 999),
      );
    });

    test('dayKey and parseDayKey round-trip cleanly', () {
      final dt = DateTime(2026, 3, 5, 19, 10);
      final key = HydraDateUtils.dayKey(dt);
      expect(key, '2026-03-05');
      expect(HydraDateUtils.parseDayKey(key), DateTime(2026, 3, 5));
    });

    test('parseDayKey throws FormatException on malformed input', () {
      expect(() => HydraDateUtils.parseDayKey('2026/11/26'), throwsFormatException);
    });

    test('daysEndingAt returns ascending sequence ending at anchor', () {
      final days = HydraDateUtils.daysEndingAt(DateTime(2026, 11, 26, 18), 7);
      expect(days, hasLength(7));
      expect(days.first, DateTime(2026, 11, 20));
      expect(days.last, DateTime(2026, 11, 26));
    });

    test('monthGridDays aligns Monday-first full weeks', () {
      // November 2026 starts on Sunday (7) -> 6 leading days (Oct 26..31) + 30 + 6 trailing? 6+30=36 -> 42 cells
      final grid = HydraDateUtils.monthGridDays(2026, 11);
      expect(grid.length % 7, 0);
      expect(grid.first.weekday, DateTime.monday);
      expect(grid.last.weekday, DateTime.sunday);
      expect(grid.any((d) => d.month == 11 && d.day == 1), isTrue);
      expect(grid.any((d) => d.month == 11 && d.day == 30), isTrue);
    });

    test('relativeDayLabel handles Today, Yesterday, and older dates', () {
      final now = DateTime(2026, 11, 26, 12);
      expect(HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 26), now), 'Today');
      expect(
        HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 25), now),
        'Yesterday',
      );
      expect(
        HydraDateUtils.relativeDayLabel(DateTime(2026, 11, 20), now),
        isNot('Today'),
      );
    });

    test('formatMinutesOfDay renders 8:00 AM and 10:00 PM', () {
      expect(HydraDateUtils.formatMinutesOfDay(480), contains('8:00'));
      expect(HydraDateUtils.formatMinutesOfDay(1320), contains('10:00'));
    });
  });
}
