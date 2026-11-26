import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';

void main() {
  group('StreakStats matrix', () {
    for (final count in [0, 1, 3, 7, 14, 30]) {
      test('constructs StreakStats with current=$count', () {
        final stats = StreakStats(
          currentStreak: count,
          longestStreak: count + 2,
          totalDaysMet: count + 5,
        );
        expect(stats.currentStreak, count);
        expect(stats.longestStreak, count + 2);
        expect(stats.totalDaysMet, count + 5);
      });
    }
  });
}
