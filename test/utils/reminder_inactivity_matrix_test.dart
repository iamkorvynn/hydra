import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/reminder_calculator.dart';

void main() {
  group('ReminderCalculator inactivity hours matrix', () {
    final lastLog = DateTime(2026, 11, 26, 10, 0);

    for (final hours in [1, 2, 3, 4, 5, 6]) {
      test('schedules inactivity nudge $hours hour(s) after last log', () {
        final plan = ReminderCalculator.computePlan(
          settings: HydraSettings(
            inactivityReminderEnabled: true,
            inactivityHours: hours,
          ),
          lastEntryTime: lastLog,
        );
        expect(plan.inactivityTriggerAt, lastLog.add(Duration(hours: hours)));
        expect(plan.inactivityHours, hours);
      });
    }
  });
}
