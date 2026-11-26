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

  group('HydraController edit matrix', () {
    for (final newAmount in [100, 400, 800, 1250]) {
      test('updateEntry changes amount to $newAmount and supports undo', () async {
        final db = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final controller = HydraController(
          waterRepository: WaterRepository(db),
          settingsRepository: SettingsRepository(db),
          notificationClient: NoopNotificationClient(),
          clock: () => DateTime(2026, 11, 26, 11, 0),
        );
        await controller.initialize();

        final created = await controller.addWater(250, note: 'Initial');
        await controller.updateEntry(
          created.copyWith(amountMl: newAmount, note: 'Updated'),
        );
        expect(controller.todaySummary.totalMl, newAmount);
        expect(controller.lastUndo?.type, UndoActionType.edited);

        await controller.undoLastAction();
        expect(controller.todaySummary.totalMl, 250);
        await db.close();
      });
    }
  });
}
