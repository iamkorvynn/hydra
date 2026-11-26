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

  late HydraDatabase db;
  late HydraController controller;
  final fixedNow = DateTime(2026, 11, 26, 15, 0);

  setUp(() async {
    db = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    controller = HydraController(
      waterRepository: WaterRepository(db),
      settingsRepository: SettingsRepository(db),
      notificationClient: NoopNotificationClient(),
      clock: () => fixedNow,
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HydraController streak & milestone projections', () {
    test('computes 3-day streak milestone and updates when goal changes', () async {
      await controller.addWater(2000, timestamp: DateTime(2026, 11, 24, 12));
      await controller.addWater(2100, timestamp: DateTime(2026, 11, 25, 12));
      await controller.addWater(2200, timestamp: DateTime(2026, 11, 26, 12));

      expect(controller.streakStats.currentStreak, 3);
      expect(controller.streakMilestone, '3-day streak!');

      await controller.updateSettings(const HydraSettings(dailyGoalMl: 2500));
      expect(controller.streakStats.currentStreak, 0);
      expect(controller.streakMilestone, isNull);
    });

    test('summaryForDay and entriesForDay isolate individual calendar days', () async {
      await controller.addWater(300, timestamp: DateTime(2026, 11, 25, 9));
      await controller.addWater(500, timestamp: DateTime(2026, 11, 26, 9));

      expect(controller.summaryForDay(DateTime(2026, 11, 25)).totalMl, 300);
      expect(controller.entriesForDay(DateTime(2026, 11, 25)), hasLength(1));
      expect(controller.summaryForDay(DateTime(2026, 11, 24)).totalMl, 0);
    });
  });
}
