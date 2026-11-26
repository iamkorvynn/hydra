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

  group('HydraController quick-add matrix', () {
    for (final amount in [100, 200, 250, 330, 500]) {
      test('addWater($amount) updates todaySummary and undo stack', () async {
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

        await controller.addWater(amount);
        expect(controller.todaySummary.totalMl, amount);
        expect(controller.todaySummary.remainingMl, 2000 - amount);
        expect(controller.lastUndo?.type, UndoActionType.added);

        await db.close();
      });
    }
  });
}
