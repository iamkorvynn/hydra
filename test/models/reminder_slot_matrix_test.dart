import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/reminder_schedule.dart';

void main() {
  group('ReminderSlot minutesOfDay matrix', () {
    const cases = <(int, int, int)>[
      (0, 0, 0),
      (8, 0, 480),
      (10, 30, 630),
      (12, 0, 720),
      (17, 45, 1065),
      (22, 0, 1320),
    ];

    for (final (hour, minute, expectedMinutes) in cases) {
      test('computes $hour:$minute as $expectedMinutes minutes', () {
        final slot = ReminderSlot(
          id: expectedMinutes,
          hour: hour,
          minute: minute,
          title: 'Hydra',
          body: 'Drink water',
        );
        expect(slot.minutesOfDay, expectedMinutes);
      });
    }
  });
}
