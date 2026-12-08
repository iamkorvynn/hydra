import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/monthly_heatmap_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MonthlyHeatmapCard', () {
    testWidgets('renders month heatmap and inspects tapped day intake', (tester) async {
      final month = DateTime(2026, 11, 1);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthlyHeatmapCard(
                month: month,
                goalMl: 2500,
                summaryLookup: (day) => DailySummary(
                  date: day,
                  totalMl: day.day == 10 ? 2500 : 0,
                  goalMl: 2500,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('November'), findsOneWidget);
      expect(find.text('Tap any day to inspect intake'), findsOneWidget);
      expect(find.text('Goal: 2,500 ml'), findsOneWidget);
      expect(find.text('Daily goal 2,500 ml'), findsOneWidget);
      expect(find.text('Less'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      await tester.tap(find.text('10'));
      await tester.pump();

      expect(find.text('Nov 10 · 2,500 ml (100% of goal)'), findsOneWidget);
    });
  });
}
