import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils calendar grid', () {
    test('handles February 2026 (non-leap, 28 days)', () {
      final grid = HydraDateUtils.monthGridDays(2026, 2);
      expect(grid.length % 7, 0);
      expect(grid.where((d) => d.month == 2).length, 28);
      expect(grid.first.weekday, DateTime.monday);
      expect(grid.last.weekday, DateTime.sunday);
    });

    test('handles February 2024 (leap year, 29 days)', () {
      final grid = HydraDateUtils.monthGridDays(2024, 2);
      expect(grid.where((d) => d.month == 2).length, 29);
      expect(grid.any((d) => d.month == 2 && d.day == 29), isTrue);
    });

    test('handles month starting on Monday without extra leading week', () {
      // June 2026 starts on Monday (June 1, 2026)
      final grid = HydraDateUtils.monthGridDays(2026, 6);
      expect(grid.first, DateTime(2026, 6, 1));
      expect(grid.length, 35);
    });

    test('handles December to January year boundary cleanly', () {
      final grid = HydraDateUtils.monthGridDays(2026, 12);
      expect(grid.any((d) => d.year == 2027 && d.month == 1), isTrue);
    });

    test('daysEndingAt handles count <= 0 and single day', () {
      expect(HydraDateUtils.daysEndingAt(DateTime(2026, 11, 26), 0), isEmpty);
      expect(HydraDateUtils.daysEndingAt(DateTime(2026, 11, 26), -3), isEmpty);
      final single = HydraDateUtils.daysEndingAt(DateTime(2026, 11, 26, 23), 1);
      expect(single, [DateTime(2026, 11, 26)]);
    });
  });
}
