import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/reminder_schedule.dart';
import 'package:hydra/widgets/reminder_preview_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ReminderPreviewSheet', () {
    testWidgets('renders disabled notice when reminders are turned off', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReminderPreviewSheet(
              plan: ReminderPlan(remindersEnabled: false, dailySlots: []),
            ),
          ),
        ),
      );

      expect(
        find.text('Recurring daily reminders are currently turned off.'),
        findsOneWidget,
      );
    });

    testWidgets('renders daily slot chips and inactivity banner', (tester) async {
      final plan = ReminderPlan(
        remindersEnabled: true,
        dailySlots: const [
          ReminderSlot(id: 1, hour: 8, minute: 0, title: 'Hydra', body: 'Sip'),
          ReminderSlot(id: 2, hour: 10, minute: 0, title: 'Hydra', body: 'Sip'),
        ],
        inactivityTriggerAt: DateTime(2026, 11, 26, 15, 0),
        inactivityHours: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReminderPreviewSheet(plan: plan),
          ),
        ),
      );

      expect(find.byType(Chip), findsNWidgets(2));
      expect(find.textContaining('3h without a log'), findsOneWidget);
    });
  });
}
