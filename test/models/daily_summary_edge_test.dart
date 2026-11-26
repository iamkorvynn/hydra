import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';

void main() {
  group('DailySummary edge cases', () {
    final day = DateTime(2026, 11, 26);

    test('exact goal match yields 100%, 0 remaining, 0 overflow, and isGoalMet true', () {
      final summary = DailySummary(date: day, totalMl: 2000, goalMl: 2000);
      expect(summary.percentage, 100);
      expect(summary.remainingMl, 0);
      expect(summary.overflowMl, 0);
      expect(summary.isGoalMet, isTrue);
      expect(summary.clampedProgress, 1.0);
    });

    test('zero intake yields 0% and full remaining ml', () {
      final summary = DailySummary(date: day, totalMl: 0, goalMl: 2500);
      expect(summary.percentage, 0);
      expect(summary.remainingMl, 2500);
      expect(summary.overflowMl, 0);
      expect(summary.isGoalMet, isFalse);
      expect(summary.clampedProgress, 0.0);
    });

    test('negative goalMl is treated safely as unmet', () {
      final summary = DailySummary(date: day, totalMl: 300, goalMl: -100);
      expect(summary.progressRatio, 0.0);
      expect(summary.isGoalMet, isFalse);
    });

    test('inequality detects differing entryCount or totalMl', () {
      final a = DailySummary(date: day, totalMl: 1000, goalMl: 2000, entryCount: 2);
      final b = DailySummary(date: day, totalMl: 1000, goalMl: 2000, entryCount: 3);
      final c = DailySummary(date: day, totalMl: 1100, goalMl: 2000, entryCount: 2);
      expect(a, isNot(equals(b)));
      expect(a, isNot(equals(c)));
    });
  });
}
