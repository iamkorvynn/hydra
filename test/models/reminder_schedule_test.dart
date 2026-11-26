import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/reminder_schedule.dart';

void main() {
  group('ReminderSchedule models', () {
    test('ReminderSlot computes minutesOfDay and equality', () {
      const slotA = ReminderSlot(
        id: 100,
        hour: 8,
        minute: 30,
        title: 'Hydra reminder',
        body: 'Time for a glass of water',
      );
      const slotB = ReminderSlot(
        id: 100,
        hour: 8,
        minute: 30,
        title: 'Hydra reminder',
        body: 'Time for a glass of water',
      );
      expect(slotA.minutesOfDay, 510);
      expect(slotA, slotB);
      expect(slotA.hashCode, slotB.hashCode);
    });

    test('ReminderPlan exposes daily slots and inactivity trigger', () {
      final trigger = DateTime(2026, 11, 26, 14, 0);
      final plan = ReminderPlan(
        remindersEnabled: true,
        dailySlots: const [
          ReminderSlot(
            id: 1,
            hour: 10,
            minute: 0,
            title: 'Sip water',
            body: 'Stay hydrated',
          ),
        ],
        inactivityTriggerAt: trigger,
        inactivityHours: 3,
      );
      expect(plan.remindersEnabled, isTrue);
      expect(plan.dailySlots, hasLength(1));
      expect(plan.inactivityTriggerAt, trigger);
      expect(plan.inactivityHours, 3);
    });
  });
}
