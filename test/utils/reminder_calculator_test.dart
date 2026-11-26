import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/reminder_calculator.dart';

void main() {
  group('ReminderCalculator', () {
    test('generates 8 slots for default 8 AM - 10 PM every 2 hours', () {
      const settings = HydraSettings();
      final plan = ReminderCalculator.computePlan(settings: settings);
      expect(plan.remindersEnabled, isTrue);
      expect(plan.dailySlots, hasLength(8));
      expect(plan.dailySlots.first.hour, 8);
      expect(plan.dailySlots.first.minute, 0);
      expect(plan.dailySlots.last.hour, 22);
      expect(plan.dailySlots.last.minute, 0);
    });

    test('returns empty slots when reminders are disabled', () {
      const settings = HydraSettings(remindersEnabled: false);
      final plan = ReminderCalculator.computePlan(settings: settings);
      expect(plan.remindersEnabled, isFalse);
      expect(plan.dailySlots, isEmpty);
    });

    test('computes inactivity trigger relative to last entry time', () {
      const settings = HydraSettings(
        inactivityReminderEnabled: true,
        inactivityHours: 3,
      );
      final lastLog = DateTime(2026, 11, 26, 11, 15);
      final plan = ReminderCalculator.computePlan(
        settings: settings,
        lastEntryTime: lastLog,
      );
      expect(plan.inactivityTriggerAt, DateTime(2026, 11, 26, 14, 15));
      expect(plan.inactivityHours, 3);
    });
  });
}
