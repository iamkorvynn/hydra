import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/widgets/trend_badge_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('TrendBadgeCard edge cases', () {
    testWidgets('renders downward and steady trend variants', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TrendBadgeCard(
                  title: '7-day summary',
                  stats: PeriodStats(
                    daysCount: 7,
                    totalMl: 7000,
                    averageDailyMl: 1000,
                    daysMet: 1,
                  ),
                  trend: HydrationTrend(
                    direction: TrendDirection.down,
                    recentAverageMl: 800,
                    previousAverageMl: 1200,
                    deltaMl: -400,
                    deltaPercent: -33.3,
                  ),
                ),
                TrendBadgeCard(
                  title: '30-day summary',
                  stats: PeriodStats(
                    daysCount: 30,
                    totalMl: 0,
                    averageDailyMl: 0,
                    daysMet: 0,
                  ),
                  trend: HydrationTrend.flat,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('-400 ml/d'), findsOneWidget);
      expect(find.text('Steady'), findsOneWidget);
      expect(find.text('1/7'), findsOneWidget);
      expect(find.text('0/30'), findsOneWidget);
      expect(find.byIcon(Icons.trending_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.trending_flat_rounded), findsOneWidget);
    });
  });
}
