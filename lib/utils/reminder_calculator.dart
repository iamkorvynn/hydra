import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/reminder_schedule.dart';

/// Builds deterministic daily hydration reminder slots and inactivity triggers.
abstract final class ReminderCalculator {
  static const int baseSlotNotificationId = 1000;
  static const int inactivityNotificationId = 2000;

  static const List<String> _nudgeMessages = [
    'Time for a refreshing glass of water.',
    'Keep your hydration streak flowing — take a few sips!',
    'Water break! Your body will thank you.',
    'Quick hydration check-in — grab some water.',
    'Stay steady and energized with a sip of water.',
  ];

  /// Computes a [ReminderPlan] from [settings] and the user's [lastEntryTime].
  static ReminderPlan computePlan({
    required HydraSettings settings,
    DateTime? lastEntryTime,
    DateTime? now,
  }) {
    final slots = <ReminderSlot>[];
    if (settings.remindersEnabled &&
        settings.reminderIntervalMinutes >= 15 &&
        settings.reminderEndMinutes > settings.reminderStartMinutes) {
      var cursor = settings.reminderStartMinutes;
      var index = 0;
      while (cursor <= settings.reminderEndMinutes && index < 48) {
        slots.add(
          ReminderSlot(
            id: baseSlotNotificationId + index,
            hour: cursor ~/ 60,
            minute: cursor % 60,
            title: 'Hydra reminder',
            body: _nudgeMessages[index % _nudgeMessages.length],
          ),
        );
        cursor += settings.reminderIntervalMinutes;
        index++;
      }
    }

    DateTime? inactivityTriggerAt;
    if (settings.inactivityReminderEnabled && settings.inactivityHours > 0) {
      final baseTime = lastEntryTime ?? now ?? DateTime.now();
      inactivityTriggerAt =
          baseTime.add(Duration(hours: settings.inactivityHours));
    }

    return ReminderPlan(
      remindersEnabled: settings.remindersEnabled,
      dailySlots: List.unmodifiable(slots),
      inactivityTriggerAt: inactivityTriggerAt,
      inactivityHours:
          settings.inactivityReminderEnabled ? settings.inactivityHours : null,
    );
  }
}
