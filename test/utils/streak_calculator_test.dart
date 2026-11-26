import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    final today = DateTime(2026, 11, 26);

    test('returns empty stats when history is empty', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {},
        goalMl: 2000,
        now: today,
      );
      expect(stats, StreakStats.empty);
    });

    test('counts current streak including today when today is met', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-24': 2000,
          '2026-11-25': 2100,
          '2026-11-26': 2200,
        },
        goalMl: 2000,
        now: today,
      );
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
      expect(stats.totalDaysMet, 3);
      expect(stats.lastMetDate, DateTime(2026, 11, 26));
    });

    test('preserves active streak from yesterday when today is in progress', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-23': 2000,
          '2026-11-24': 2000,
          '2026-11-25': 2000,
          '2026-11-26': 500,
        },
        goalMl: 2000,
        now: today,
      );
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
    });

    test('breaks current streak when neither today nor yesterday met goal', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-20': 2100,
          '2026-11-21': 2200,
          '2026-11-22': 2000,
          '2026-11-23': 2000,
          '2026-11-26': 500,
        },
        goalMl: 2000,
        now: today,
      );
      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 4);
      expect(stats.longestStreakStart, DateTime(2026, 11, 20));
      expect(stats.longestStreakEnd, DateTime(2026, 11, 23));
    });
  });
}
