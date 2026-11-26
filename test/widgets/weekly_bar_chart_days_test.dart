import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WeeklyBarChart weekday labels', () {
    testWidgets('displays all 7 weekday labels and formatted goal', (tester) async {
      final series = List.generate(
        7,
        (i) => DailySummary(
          date: DateTime(2026, 11, 20 + i),
          totalMl: (i + 1) * 300,
          goalMl: 2500,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeeklyBarChart(series: series, goalMl: 2500),
          ),
        ),
      );

      expect(find.text('Goal 2,500 ml'), findsOneWidget);
      for (final day in ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu']) {
        expect(find.text(day), findsOneWidget);
      }
    });
  });
}
