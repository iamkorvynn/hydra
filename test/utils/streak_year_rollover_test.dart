import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator year & leap-year rollovers', () {
    test('continues streak across Feb 28 -> Feb 29 -> Mar 1 in leap year 2024', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2024-02-28': 2000,
          '2024-02-29': 2000,
          '2024-03-01': 2000,
        },
        goalMl: 2000,
        now: DateTime(2024, 3, 1, 18),
      );
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
    });

    test('continues streak across Feb 28 -> Mar 1 in non-leap year 2026', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-02-27': 2000,
          '2026-02-28': 2000,
          '2026-03-01': 2000,
        },
        goalMl: 2000,
        now: DateTime(2026, 3, 1, 18),
      );
      expect(stats.currentStreak, 3);
    });

    test('maintains yesterday streak if today is still below goal', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-24': 2000,
          '2026-11-25': 2000,
          '2026-11-26': 1000,
        },
        goalMl: 2000,
        now: DateTime(2026, 11, 26, 10),
      );
      expect(stats.currentStreak, 2);
      expect(stats.lastMetDate, DateTime(2026, 11, 25));
    });
  });
}
