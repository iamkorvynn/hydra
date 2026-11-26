import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hydra/models/reminder_schedule.dart';
import 'package:hydra/utils/reminder_calculator.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Abstraction over local notification scheduling for hydration reminders.
abstract class HydrationNotificationClient {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> applyPlan(ReminderPlan plan);
  Future<void> cancelAll();
}

/// Production implementation backed by `flutter_local_notifications`.
class LocalNotificationService implements HydrationNotificationClient {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _channelId = 'hydra_reminders';
  static const String _channelName = 'Hydration Reminders';
  static const String _channelDesc =
      'Periodic nudges to help you reach your daily water goal.';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosImpl?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    return true;
  }

  @override
  Future<void> applyPlan(ReminderPlan plan) async {
    await initialize();
    await _plugin.cancelAll();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final now = tz.TZDateTime.now(tz.local);

    if (plan.remindersEnabled) {
      for (final slot in plan.dailySlots) {
        var scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          slot.hour,
          slot.minute,
        );
        if (!scheduled.isAfter(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          slot.id,
          slot.title,
          slot.body,
          scheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    }

    final trigger = plan.inactivityTriggerAt;
    if (trigger != null && trigger.isAfter(DateTime.now())) {
      final tzTrigger = tz.TZDateTime.from(trigger, tz.local);
      final hours = plan.inactivityHours ?? 3;
      await _plugin.zonedSchedule(
        ReminderCalculator.inactivityNotificationId,
        'Time to hydrate',
        "You haven't logged water in $hours hour${hours == 1 ? '' : 's'}.",
        tzTrigger,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAll();
  }
}

/// No-op notification client for headless unit/widget tests.
class NoopNotificationClient implements HydrationNotificationClient {
  ReminderPlan? lastPlan;
  int applyCount = 0;
  int cancelCount = 0;
  bool initialized = false;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> applyPlan(ReminderPlan plan) async {
    lastPlan = plan;
    applyCount++;
  }

  @override
  Future<void> cancelAll() async {
    cancelCount++;
  }
}
