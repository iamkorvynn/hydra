import 'package:flutter/foundation.dart';

/// A scheduled daily hydration notification slot.
@immutable
class ReminderSlot {
  const ReminderSlot({
    required this.id,
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
  });

  final int id;
  final int hour;
  final int minute;
  final String title;
  final String body;

  /// Minutes from midnight (`hour * 60 + minute`).
  int get minutesOfDay => hour * 60 + minute;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReminderSlot &&
        other.id == id &&
        other.hour == hour &&
        other.minute == minute &&
        other.title == title &&
        other.body == body;
  }

  @override
  int get hashCode => Object.hash(id, hour, minute, title, body);
}

/// Complete computed notification plan from user settings and last log time.
@immutable
class ReminderPlan {
  const ReminderPlan({
    required this.remindersEnabled,
    required this.dailySlots,
    this.inactivityTriggerAt,
    this.inactivityHours,
  });

  final bool remindersEnabled;
  final List<ReminderSlot> dailySlots;
  final DateTime? inactivityTriggerAt;
  final int? inactivityHours;
}
