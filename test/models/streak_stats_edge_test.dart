import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';

void main() {
  group('StreakStats edge cases', () {
    test('detects inequality when streak dates differ', () {
      final a = StreakStats(
        currentStreak: 2,
        longestStreak: 5,
        totalDaysMet: 8,
        lastMetDate: DateTime(2026, 11, 26),
        longestStreakStart: DateTime(2026, 11, 10),
        longestStreakEnd: DateTime(2026, 11, 14),
      );
      final b = StreakStats(
        currentStreak: 2,
        longestStreak: 5,
        totalDaysMet: 8,
        lastMetDate: DateTime(2026, 11, 25),
        longestStreakStart: DateTime(2026, 11, 10),
        longestStreakEnd: DateTime(2026, 11, 14),
      );
      expect(a, isNot(equals(b)));
    });

    test('supports longest streak greater than current streak', () {
      final stats = StreakStats(
        currentStreak: 1,
        longestStreak: 14,
        totalDaysMet: 20,
        lastMetDate: DateTime(2026, 11, 26),
      );
      expect(stats.longestStreak, greaterThan(stats.currentStreak));
      expect(stats.totalDaysMet, 20);
    });
  });
}
