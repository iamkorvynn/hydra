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

  group('HydraController clock boundary transitions', () {
    test('refresh updates todaySummary when clock advances past midnight', () async {
      var currentTime = DateTime(2026, 11, 25, 23, 55);
      final db = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = HydraController(
        waterRepository: WaterRepository(db),
        settingsRepository: SettingsRepository(db),
        notificationClient: NoopNotificationClient(),
        clock: () => currentTime,
      );
      await controller.initialize();
      await controller.addWater(2000);
      expect(controller.todaySummary.totalMl, 2000);

      currentTime = DateTime(2026, 11, 26, 0, 5);
      await controller.refresh();
      expect(controller.todaySummary.totalMl, 0);
      expect(controller.streakStats.currentStreak, 1);
      expect(controller.streakAtRisk, isTrue);
      await db.close();
    });
  });
}
