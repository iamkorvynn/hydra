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

  group('HydraController import matrix', () {
    test('returns 0 when importing valid JSON with zero entries', () async {
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: NoopNotificationClient(),
        clock: () => DateTime(2026, 11, 26, 10),
      );
      await controller.initialize();

      final emptyJson = controller.exportJson();
      expect(await controller.importJsonBackup(emptyJson), 0);
      expect(controller.allEntries, isEmpty);
      await db.close();
    });

    test('imports multi-day entries and recalculates streaks', () async {
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: NoopNotificationClient(),
        clock: () => DateTime(2026, 11, 26, 18),
      );
      await controller.initialize();

      const payload = '''
      {
        "app": "Hydra",
        "entries": [
          {"amountMl": 2000, "timestamp": "2026-11-25T12:00:00.000"},
          {"amountMl": 2100, "timestamp": "2026-11-26T12:00:00.000"}
        ]
      }
      ''';
      expect(await controller.importJsonBackup(payload), 2);
      expect(controller.streakStats.currentStreak, 2);
      await db.close();
    });
  });
}
