import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/best_days_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BestDaysCard', () {
    testWidgets('renders empty message when bestDays is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BestDaysCard(bestDays: []),
          ),
        ),
      );

      expect(find.text('Top hydration days'), findsOneWidget);
      expect(
        find.textContaining('highest-intake days will appear here'),
        findsOneWidget,
      );
    });

    testWidgets('renders ranked days and goal completion icons', (tester) async {
      final days = [
        DailySummary(date: DateTime(2026, 11, 25), totalMl: 2600, goalMl: 2000),
        DailySummary(date: DateTime(2026, 11, 24), totalMl: 1800, goalMl: 2000),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BestDaysCard(bestDays: days),
          ),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('2,600 ml'), findsOneWidget);
      expect(find.text('1,800 ml'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
    });
  });
}
