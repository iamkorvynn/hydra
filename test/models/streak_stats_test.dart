import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';

void main() {
  group('StreakStats', () {
    test('empty constant has zero counts and null dates', () {
      expect(StreakStats.empty.currentStreak, 0);
      expect(StreakStats.empty.longestStreak, 0);
      expect(StreakStats.empty.totalDaysMet, 0);
      expect(StreakStats.empty.lastMetDate, isNull);
      expect(StreakStats.empty.longestStreakStart, isNull);
      expect(StreakStats.empty.longestStreakEnd, isNull);
    });

    test('value equality compares all fields', () {
      final d1 = DateTime(2026, 11, 20);
      final d2 = DateTime(2026, 11, 26);
      final a = StreakStats(
        currentStreak: 3,
        longestStreak: 7,
        totalDaysMet: 15,
        lastMetDate: d2,
        longestStreakStart: d1,
        longestStreakEnd: d2,
      );
      final b = StreakStats(
        currentStreak: 3,
        longestStreak: 7,
        totalDaysMet: 15,
        lastMetDate: d2,
        longestStreakStart: d1,
        longestStreakEnd: d2,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
