import 'package:flutter_test/flutter_test.dart';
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
  late HydraController controller;

  setUp(() async {
    db = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    controller = HydraController(
      waterRepository: WaterRepository(db),
      settingsRepository: SettingsRepository(db),
      notificationClient: NoopNotificationClient(),
      clock: () => DateTime(2026, 11, 26, 15, 0),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HydraController patterns & insights projections', () {
    test('ranks topBestDays and evaluates todayPace accurately', () async {
      await controller.addWater(1200, timestamp: DateTime(2026, 11, 24, 10));
      await controller.addWater(2600, timestamp: DateTime(2026, 11, 25, 11));
      await controller.addWater(1100, timestamp: DateTime(2026, 11, 26, 12));

      expect(controller.topBestDays.first.totalMl, 2600);
      expect(controller.todayPace.expectedByNowMl, 1000);
      expect(controller.todayPace.isOnTrack, isTrue);
      expect(controller.nextReminderAt, DateTime(2026, 11, 26, 16, 0));
    });

    test('recentEntries caps at 10 newest items', () async {
      for (var i = 0; i < 14; i++) {
        await controller.addWater(
          100 + i,
          timestamp: DateTime(2026, 11, 26, 6, i),
        );
      }
      expect(controller.allEntries, hasLength(14));
      expect(controller.recentEntries, hasLength(10));
      expect(controller.recentEntries.first.amountMl, 113);
    });
  });
}
