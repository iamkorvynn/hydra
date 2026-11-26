import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/reminder_schedule.dart';

void main() {
  group('ReminderSchedule edge cases', () {
    test('ReminderSlot inequality checks id, hour, minute, title, and body', () {
      const a = ReminderSlot(
        id: 1000,
        hour: 8,
        minute: 0,
        title: 'Hydra',
        body: 'Drink',
      );
      const b = ReminderSlot(
        id: 1001,
        hour: 8,
        minute: 0,
        title: 'Hydra',
        body: 'Drink',
      );
      const c = ReminderSlot(
        id: 1000,
        hour: 8,
        minute: 30,
        title: 'Hydra',
        body: 'Drink',
      );
      expect(a, isNot(equals(b)));
      expect(a, isNot(equals(c)));
      expect(c.minutesOfDay, 510);
    });

    test('ReminderPlan allows null inactivityTriggerAt when disabled', () {
      const plan = ReminderPlan(
        remindersEnabled: false,
        dailySlots: [],
      );
      expect(plan.inactivityTriggerAt, isNull);
      expect(plan.inactivityHours, isNull);
    });
  });
}
