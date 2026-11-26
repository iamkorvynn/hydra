import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator long history & boundaries', () {
    test('returns empty when goalMl is 0 or no day meets goal', () {
      expect(
        StreakCalculator.calculate(
          dailyTotals: const {'2026-11-26': 1500},
          goalMl: 0,
        ),
        StreakStats.empty,
      );
      expect(
        StreakCalculator.calculate(
          dailyTotals: const {'2026-11-26': 1999},
          goalMl: 2000,
        ),
        StreakStats.empty,
      );
    });

    test('handles month and year boundary streaks continuously', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2025-12-30': 2000,
          '2025-12-31': 2000,
          '2026-01-01': 2000,
          '2026-01-02': 2000,
        },
        goalMl: 2000,
        now: DateTime(2026, 1, 2, 20),
      );
      expect(stats.currentStreak, 4);
      expect(stats.longestStreak, 4);
      expect(stats.longestStreakStart, DateTime(2025, 12, 30));
      expect(stats.longestStreakEnd, DateTime(2026, 1, 2));
    });

    test('ignores future met dates when calculating current streak from now', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-25': 2000,
          '2026-11-26': 2000,
          '2026-11-28': 2000,
        },
        goalMl: 2000,
        now: DateTime(2026, 11, 26),
      );
      expect(stats.currentStreak, 2);
      expect(stats.totalDaysMet, 3);
    });

    test('picks the most recent run when two streaks tie for longest', () {
      final stats = StreakCalculator.calculate(
        dailyTotals: const {
          '2026-11-01': 2000,
          '2026-11-02': 2000,
          '2026-11-10': 2000,
          '2026-11-11': 2000,
        },
        goalMl: 2000,
        now: DateTime(2026, 11, 26),
      );
      expect(stats.longestStreak, 2);
      expect(stats.longestStreakStart, DateTime(2026, 11, 10));
      expect(stats.longestStreakEnd, DateTime(2026, 11, 11));
    });
  });
}
