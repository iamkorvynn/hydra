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

  group('HydraController export formats', () {
    test('exportCsv and exportJson reflect entries in chronological/descending order', () async {
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: NoopNotificationClient(),
        clock: () => DateTime(2026, 11, 26, 16),
      );
      await controller.initialize();

      await controller.addWater(200, note: 'First');
      await controller.addWater(350, note: 'Second, with comma');

      final csv = controller.exportCsv();
      expect(csv, contains('id,timestamp,amount_ml,note'));
      expect(csv, contains('"Second, with comma"'));
      expect(csv, contains(',200,First'));

      final json = controller.exportJson();
      expect(json, contains('"amountMl": 350'));
      expect(json, contains('"amountMl": 200'));
      await db.close();
    });
  });
}
