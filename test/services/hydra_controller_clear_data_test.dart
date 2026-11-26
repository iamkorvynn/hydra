import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('HydraController clearAllData', () {
    test('clears entries, settings, undo stack, and cancels notifications', () async {
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final notifications = NoopNotificationClient();
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: notifications,
        clock: () => DateTime(2026, 11, 26, 15),
      );
      await controller.initialize();

      await controller.updateSettings(
        const HydraSettings(dailyGoalMl: 3000, themeMode: ThemeMode.dark),
      );
      await controller.addWater(500);
      expect(controller.canUndo, isTrue);

      await controller.clearAllData();
      expect(controller.allEntries, isEmpty);
      expect(controller.settings, const HydraSettings());
      expect(controller.canUndo, isFalse);
      expect(controller.lastAppliedPlan, isNull);
      expect(notifications.cancelCount, greaterThan(0));
      await db.close();
    });
  });
}
