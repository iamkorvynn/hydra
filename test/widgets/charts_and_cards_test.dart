import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:hydra/widgets/hourly_intake_chart.dart';
import 'package:hydra/widgets/stat_card.dart';
import 'package:hydra/widgets/streak_summary_card.dart';
import 'package:hydra/widgets/trend_badge_card.dart';
import 'package:hydra/widgets/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Cards and charts widgets', () {
    testWidgets('StatCard and EmptyStateView display content and action', (tester) async {
      var acted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const StatCard(
                  icon: Icons.water_drop,
                  label: 'Weekly avg',
                  value: '1,850 ml',
                  subtitle: 'Last 7 days',
                ),
                EmptyStateView(
                  icon: Icons.opacity,
                  title: 'No entries yet',
                  subtitle: 'Tap quick-add above',
                  actionLabel: 'Log water',
                  onAction: () => acted = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Weekly avg'), findsOneWidget);
      expect(find.text('1,850 ml'), findsOneWidget);
      expect(find.text('No entries yet'), findsOneWidget);
      await tester.tap(find.text('Log water'));
      await tester.pump();
      expect(acted, isTrue);
    });

    testWidgets('StreakSummaryCard formats singular and plural days', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StreakSummaryCard(
              stats: StreakStats(
                currentStreak: 1,
                longestStreak: 5,
                totalDaysMet: 12,
              ),
            ),
          ),
        ),
      );

      expect(find.text('1 day'), findsOneWidget);
      expect(find.text('5 days'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('WeeklyBarChart, HourlyIntakeChart, and TrendBadgeCard render data', (tester) async {
      final series = List.generate(
        7,
        (i) => DailySummary(
          date: DateTime(2026, 11, 20 + i),
          totalMl: i * 400,
          goalMl: 2000,
        ),
      );
      final hourly = List.generate(
        24,
        (h) => HourlyAverage(
          hour: h,
          averageMl: h == 9 ? 450 : 0,
          totalMl: h == 9 ? 900 : 0,
          entryCount: h == 9 ? 2 : 0,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  WeeklyBarChart(series: series, goalMl: 2000),
                  HourlyIntakeChart(hourlyAverages: hourly),
                  const TrendBadgeCard(
                    title: '7-day overview',
                    stats: PeriodStats(
                      daysCount: 7,
                      totalMl: 8400,
                      averageDailyMl: 1200,
                      daysMet: 2,
                    ),
                    trend: HydrationTrend(
                      direction: TrendDirection.up,
                      recentAverageMl: 1600,
                      previousAverageMl: 800,
                      deltaMl: 800,
                      deltaPercent: 100,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Last 7 days vs goal'), findsOneWidget);
      expect(find.text('Average intake by hour'), findsOneWidget);
      expect(find.textContaining('Peak 9 AM'), findsOneWidget);
      expect(find.text('+800 ml/d'), findsOneWidget);
    });
  });
}
