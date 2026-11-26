import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/hydration_insights.dart';

void main() {
  group('HydrationInsights', () {
    const settings = HydraSettings(); // 8:00 AM - 10:00 PM, every 2h, goal 2000

    test('evaluatePace marks goal achieved once daily goal is met', () {
      final pace = HydrationInsights.evaluatePace(
        todaySummary: DailySummary(
          date: DateTime(2026, 11, 26),
          totalMl: 2000,
          goalMl: 2000,
        ),
        settings: settings,
        now: DateTime(2026, 11, 26, 15, 0),
      );
      expect(pace.isOnTrack, isTrue);
      expect(pace.label, 'Goal achieved for today');
    });

    test('evaluatePace checks midpoint expected intake accurately', () {
      // Midpoint of 8 AM - 10 PM (14 hours) is 3 PM -> expected 1000 ml.
      final behind = HydrationInsights.evaluatePace(
        todaySummary: DailySummary(
          date: DateTime(2026, 11, 26),
          totalMl: 500,
          goalMl: 2000,
        ),
        settings: settings,
        now: DateTime(2026, 11, 26, 15, 0),
      );
      expect(behind.expectedByNowMl, 1000);
      expect(behind.isOnTrack, isFalse);
      expect(behind.deltaMl, -500);

      final ahead = HydrationInsights.evaluatePace(
        todaySummary: DailySummary(
          date: DateTime(2026, 11, 26),
          totalMl: 1100,
          goalMl: 2000,
        ),
        settings: settings,
        now: DateTime(2026, 11, 26, 15, 0),
      );
      expect(ahead.isOnTrack, isTrue);
      expect(ahead.deltaMl, 100);
    });

    test('nextReminderTime picks next slot today or wraps to tomorrow', () {
      expect(
        HydrationInsights.nextReminderTime(
          settings: settings,
          now: DateTime(2026, 11, 26, 11, 30),
        ),
        DateTime(2026, 11, 26, 12, 0),
      );
      expect(
        HydrationInsights.nextReminderTime(
          settings: settings,
          now: DateTime(2026, 11, 26, 22, 15),
        ),
        DateTime(2026, 11, 27, 8, 0),
      );
      expect(
        HydrationInsights.nextReminderTime(
          settings: const HydraSettings(remindersEnabled: false),
          now: DateTime(2026, 11, 26, 11, 30),
        ),
        isNull,
      );
    });

    test('streakMilestoneLabel formats 3, 7, 14, and 30+ day tiers', () {
      expect(HydrationInsights.streakMilestoneLabel(2), isNull);
      expect(HydrationInsights.streakMilestoneLabel(3), '3-day streak!');
      expect(HydrationInsights.streakMilestoneLabel(7), '7-day streak!');
      expect(HydrationInsights.streakMilestoneLabel(14), '2-week streak!');
      expect(
        HydrationInsights.streakMilestoneLabel(30),
        '30+ day hydration master!',
      );
    });

    test('topBestDays ranks days descending and limits count', () {
      final entries = [
        WaterEntry(amountMl: 1200, timestamp: DateTime(2026, 11, 20, 10)),
        WaterEntry(amountMl: 2500, timestamp: DateTime(2026, 11, 21, 10)),
        WaterEntry(amountMl: 1800, timestamp: DateTime(2026, 11, 22, 10)),
        WaterEntry(amountMl: 2500, timestamp: DateTime(2026, 11, 23, 10)),
        WaterEntry(amountMl: 3000, timestamp: DateTime(2026, 11, 24, 10)),
        WaterEntry(amountMl: 900, timestamp: DateTime(2026, 11, 25, 10)),
      ];
      final top = HydrationInsights.topBestDays(entries, goalMl: 2000, limit: 3);
      expect(top, hasLength(3));
      expect(top[0].totalMl, 3000);
      expect(top[1].date, DateTime(2026, 11, 23));
      expect(top[2].date, DateTime(2026, 11, 21));
    });
  });
}
