import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late HydraDatabase db;
  late NoopNotificationClient notifications;
  late HydraController controller;
  final fixedNow = DateTime(2026, 11, 26, 10, 0);

  setUp(() async {
    db = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    notifications = NoopNotificationClient();
    controller = HydraController(
      waterRepository: WaterRepository(db),
      settingsRepository: SettingsRepository(db),
      notificationClient: notifications,
      clock: () => fixedNow,
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HydraController reminder synchronization', () {
    test('schedules inactivity nudge relative to newest water entry', () async {
      await controller.updateSettings(
        const HydraSettings(
          remindersEnabled: false,
          inactivityReminderEnabled: true,
          inactivityHours: 3,
        ),
      );
      expect(
        notifications.lastPlan?.inactivityTriggerAt,
        DateTime(2026, 11, 26, 13, 0),
      );

      await controller.addWater(250, timestamp: DateTime(2026, 11, 26, 11, 30));
      expect(
        notifications.lastPlan?.inactivityTriggerAt,
        DateTime(2026, 11, 26, 14, 30),
      );
    });

    test('requestNotificationPermissions delegates to notificationClient', () async {
      expect(await controller.requestNotificationPermissions(), isTrue);
    });
  });
}
