import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/month_calendar_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MonthCalendarCard completion tiers', () {
    testWidgets('renders all 30 days of November 2026 across varied intake tiers', (tester) async {
      final selected = <DateTime>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthCalendarCard(
                displayedMonth: DateTime(2026, 11),
                selectedDay: DateTime(2026, 11, 26),
                today: DateTime(2026, 11, 26),
                summaryLookup: (day) {
                  if (day.day == 1) return DailySummary(date: day, totalMl: 500, goalMl: 2000);
                  if (day.day == 2) return DailySummary(date: day, totalMl: 1200, goalMl: 2000);
                  if (day.day == 3) return DailySummary(date: day, totalMl: 1800, goalMl: 2000);
                  if (day.day == 4) return DailySummary(date: day, totalMl: 2100, goalMl: 2000);
                  return DailySummary(date: day, totalMl: 0, goalMl: 2000);
                },
                onSelectDay: selected.add,
                onPreviousMonth: () {},
                onNextMonth: () {},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('4').first);
      await tester.pump();
      expect(selected.single.day, 4);
    });
  });
}
