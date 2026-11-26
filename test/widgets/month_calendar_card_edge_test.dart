import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/month_calendar_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MonthCalendarCard edge cases', () {
    testWidgets('renders weekday headers M-S and dark mode tiers', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthCalendarCard(
                displayedMonth: DateTime(2026, 11),
                selectedDay: DateTime(2026, 11, 10),
                today: DateTime(2026, 11, 26),
                summaryLookup: (day) => DailySummary(
                  date: day,
                  totalMl: day.day * 80,
                  goalMl: 2000,
                ),
                onSelectDay: (_) {},
                onPreviousMonth: () {},
                onNextMonth: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('M'), findsOneWidget);
      expect(find.text('W'), findsOneWidget);
      expect(find.text('<50%'), findsOneWidget);
      expect(find.text('50–79%'), findsOneWidget);
      expect(find.text('80–99%'), findsOneWidget);
      expect(find.text('Goal met'), findsOneWidget);
    });
  });
}
