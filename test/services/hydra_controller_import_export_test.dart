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
      clock: () => DateTime(2026, 11, 26, 14, 0),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HydraController import and export', () {
    test('round-trips entries through exportJson and importJsonBackup', () async {
      await controller.addWater(250, note: 'Glass 1');
      await controller.addWater(500, note: 'Bottle');
      final exported = controller.exportJson();

      await controller.clearAllData();
      expect(controller.allEntries, isEmpty);

      final count = await controller.importJsonBackup(exported);
      expect(count, 2);
      expect(controller.todaySummary.totalMl, 750);
    });

    test('importJsonBackup rejects invalid JSON without modifying state', () async {
      await controller.addWater(200);
      await expectLater(
        () => controller.importJsonBackup('{"bad": true}'),
        throwsFormatException,
      );
      expect(controller.todaySummary.totalMl, 200);
    });
  });
}
