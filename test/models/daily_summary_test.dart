import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';

void main() {
  group('DailySummary', () {
    final day = DateTime(2026, 11, 26);

    test('calculates progress, remaining, and percentage when below goal', () {
      final summary = DailySummary(
        date: day,
        totalMl: 1250,
        goalMl: 2000,
        entryCount: 5,
      );
      expect(summary.progressRatio, closeTo(0.625, 0.0001));
      expect(summary.clampedProgress, closeTo(0.625, 0.0001));
      expect(summary.isGoalMet, isFalse);
      expect(summary.remainingMl, 750);
      expect(summary.overflowMl, 0);
      expect(summary.percentage, 63);
    });

    test('calculates overflow and clamps gauge ratio when goal exceeded', () {
      final summary = DailySummary(
        date: day,
        totalMl: 2500,
        goalMl: 2000,
        entryCount: 8,
      );
      expect(summary.progressRatio, closeTo(1.25, 0.0001));
      expect(summary.clampedProgress, 1.0);
      expect(summary.isGoalMet, isTrue);
      expect(summary.remainingMl, 0);
      expect(summary.overflowMl, 500);
      expect(summary.percentage, 125);
    });

    test('handles zero goal safely', () {
      final summary = DailySummary(date: day, totalMl: 500, goalMl: 0);
      expect(summary.progressRatio, 0.0);
      expect(summary.isGoalMet, isFalse);
      expect(summary.remainingMl, 0);
    });

    test('equality ignores time component on date', () {
      final a = DailySummary(
        date: DateTime(2026, 11, 26, 8, 0),
        totalMl: 1000,
        goalMl: 2000,
      );
      final b = DailySummary(
        date: DateTime(2026, 11, 26, 22, 0),
        totalMl: 1000,
        goalMl: 2000,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
