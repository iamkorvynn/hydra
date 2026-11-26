import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/date_utils.dart';

void main() {
  group('HydraDateUtils monthGridDays 12-month matrix', () {
    for (var month = 1; month <= 12; month++) {
      test('builds aligned Monday-Sunday grid for 2026-$month', () {
        final grid = HydraDateUtils.monthGridDays(2026, month);
        expect(grid.length % 7, 0);
        expect(grid.first.weekday, DateTime.monday);
        expect(grid.last.weekday, DateTime.sunday);
        expect(grid.any((d) => d.month == month && d.day == 1), isTrue);
      });
    }
  });
}
