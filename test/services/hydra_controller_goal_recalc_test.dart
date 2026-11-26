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

  group('HydraController goal recalculation', () {
    for (final newGoal in [1000, 1500, 2000, 3000]) {
      test('recomputes todaySummary and streakAtRisk for goal=$newGoal', () async {
        final db = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final controller = HydraController(
          waterRepository: WaterRepository(db),
          settingsRepository: SettingsRepository(db),
          notificationClient: NoopNotificationClient(),
          clock: () => DateTime(2026, 11, 26, 14),
        );
        await controller.initialize();
        await controller.addWater(1500, timestamp: DateTime(2026, 11, 25, 12));
        await controller.addWater(1200, timestamp: DateTime(2026, 11, 26, 12));

        await controller.updateSettings(HydraSettings(dailyGoalMl: newGoal));
        expect(controller.todaySummary.goalMl, newGoal);
        expect(controller.todaySummary.isGoalMet, 1200 >= newGoal);
        expect(
          controller.streakAtRisk,
          controller.streakStats.currentStreak > 0 && !controller.todaySummary.isGoalMet,
        );
        await db.close();
      });
    }
  });
}
