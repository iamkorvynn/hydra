import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WeeklyBarChart edge cases', () {
    testWidgets('renders zero intake week and high-overflow week without overflow', (tester) async {
      final zeroSeries = List.generate(
        7,
        (i) => DailySummary(
          date: DateTime(2026, 11, 20 + i),
          totalMl: 0,
          goalMl: 2000,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeeklyBarChart(series: zeroSeries, goalMl: 2000),
          ),
        ),
      );
      expect(find.text('0'), findsNWidgets(7));
      expect(find.text('Goal 2,000 ml'), findsOneWidget);

      final overflowSeries = List.generate(
        7,
        (i) => DailySummary(
          date: DateTime(2026, 11, 20 + i),
          totalMl: 3500,
          goalMl: 2000,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeeklyBarChart(series: overflowSeries, goalMl: 2000),
          ),
        ),
      );
      expect(find.text('3.5 L'), findsNWidgets(7));
    });
  });
}
