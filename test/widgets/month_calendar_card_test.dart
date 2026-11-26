import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/month_calendar_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MonthCalendarCard', () {
    testWidgets('renders month header, legend, and handles navigation/tap', (tester) async {
      DateTime? tappedDay;
      var prevTapped = false;
      var nextTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthCalendarCard(
                displayedMonth: DateTime(2026, 11),
                selectedDay: DateTime(2026, 11, 26),
                today: DateTime(2026, 11, 26),
                summaryLookup: (day) => DailySummary(
                  date: day,
                  totalMl: day.day == 26 ? 2000 : 0,
                  goalMl: 2000,
                ),
                onSelectDay: (d) => tappedDay = d,
                onPreviousMonth: () => prevTapped = true,
                onNextMonth: () => nextTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('Goal met'), findsOneWidget);

      await tester.tap(find.text('15').first);
      await tester.pump();
      expect(tappedDay?.day, 15);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pump();
      expect(prevTapped, isTrue);

      await tester.tap(find.byTooltip('Next month'));
      await tester.pump();
      expect(nextTapped, isTrue);
    });
  });
}
