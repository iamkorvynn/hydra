import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/widgets/streak_summary_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StreakSummaryCard streak-at-risk banner', () {
    testWidgets('shows warning banner when streakAtRisk is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StreakSummaryCard(
              stats: StreakStats(
                currentStreak: 4,
                longestStreak: 6,
                totalDaysMet: 10,
              ),
              streakAtRisk: true,
            ),
          ),
        ),
      );
      expect(find.text('4 days'), findsOneWidget);
      expect(
        find.text('Reach today’s goal to extend your streak'),
        findsOneWidget,
      );
    });

    testWidgets('hides warning banner when streakAtRisk is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StreakSummaryCard(
              stats: StreakStats(
                currentStreak: 4,
                longestStreak: 6,
                totalDaysMet: 10,
              ),
              streakAtRisk: false,
            ),
          ),
        ),
      );
      expect(
        find.text('Reach today’s goal to extend your streak'),
        findsNothing,
      );
    });
  });
}
