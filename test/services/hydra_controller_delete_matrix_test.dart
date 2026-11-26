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

  group('HydraController delete & restore matrix', () {
    test('deletes middle entry out of three and restores it via undo', () async {
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: NoopNotificationClient(),
        clock: () => DateTime(2026, 11, 26, 15, 0),
      );
      await controller.initialize();

      await controller.addWater(200, timestamp: DateTime(2026, 11, 26, 8));
      final second = await controller.addWater(330, timestamp: DateTime(2026, 11, 26, 11));
      await controller.addWater(500, timestamp: DateTime(2026, 11, 26, 14));

      await controller.deleteEntry(second);
      expect(controller.todaySummary.totalMl, 700);
      expect(controller.todayEntries, hasLength(2));
      expect(controller.lastUndo?.type, UndoActionType.deleted);

      await controller.undoLastAction();
      expect(controller.todaySummary.totalMl, 1030);
      expect(controller.todayEntries, hasLength(3));
      await db.close();
    });
  });
}
