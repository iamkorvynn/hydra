import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/reminder_calculator.dart';

void main() {
  group('ReminderCalculator edge cases', () {
    test('returns empty slots when window is inverted or interval < 15', () {
      const inverted = HydraSettings(
        reminderStartMinutes: 1320,
        reminderEndMinutes: 480,
      );
      expect(ReminderCalculator.computePlan(settings: inverted).dailySlots, isEmpty);

      const tinyInterval = HydraSettings(reminderIntervalMinutes: 10);
      expect(
        ReminderCalculator.computePlan(settings: tinyInterval).dailySlots,
        isEmpty,
      );
    });

    test('caps daily slots at 48 even for dense 15-minute intervals', () {
      const dense = HydraSettings(
        reminderIntervalMinutes: 15,
        reminderStartMinutes: 0,
        reminderEndMinutes: 1439,
      );
      final plan = ReminderCalculator.computePlan(settings: dense);
      expect(plan.dailySlots, hasLength(48));
      expect(plan.dailySlots.first.id, ReminderCalculator.baseSlotNotificationId);
      expect(plan.dailySlots.last.id, ReminderCalculator.baseSlotNotificationId + 47);
    });

    test('uses now as baseline for inactivity trigger when no entry logged yet', () {
      const settings = HydraSettings(
        remindersEnabled: false,
        inactivityReminderEnabled: true,
        inactivityHours: 2,
      );
      final now = DateTime(2026, 11, 26, 10, 0);
      final plan = ReminderCalculator.computePlan(settings: settings, now: now);
      expect(plan.dailySlots, isEmpty);
      expect(plan.inactivityTriggerAt, DateTime(2026, 11, 26, 12, 0));
    });
  });
}
