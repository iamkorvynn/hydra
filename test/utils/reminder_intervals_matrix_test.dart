import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/reminder_calculator.dart';

void main() {
  group('ReminderCalculator interval matrix', () {
    // Default window: 8:00 AM (480) to 10:00 PM (1320) -> span = 840 minutes
    const cases = <(int, int)>[
      (30, 29),
      (60, 15),
      (90, 10),
      (120, 8),
      (180, 5),
      (240, 4),
    ];

    for (final (intervalMinutes, expectedSlots) in cases) {
      test('produces $expectedSlots slots for $intervalMinutes-min interval', () {
        final plan = ReminderCalculator.computePlan(
          settings: HydraSettings(reminderIntervalMinutes: intervalMinutes),
        );
        expect(plan.dailySlots, hasLength(expectedSlots));
      });
    }
  });
}
