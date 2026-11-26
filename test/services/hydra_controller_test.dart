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

  late HydraDatabase dbHelper;
  late NoopNotificationClient notifications;
  late HydraController controller;
  final fixedNow = DateTime(2026, 11, 26, 15, 0);

  setUp(() async {
    dbHelper = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    notifications = NoopNotificationClient();
    controller = HydraController(
      waterRepository: WaterRepository(dbHelper),
      settingsRepository: SettingsRepository(dbHelper),
      notificationClient: notifications,
      clock: () => fixedNow,
    );
    await controller.initialize();
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('HydraController', () {
    test('initializes empty with zero intake and default settings', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.allEntries, isEmpty);
      expect(controller.todaySummary.totalMl, 0);
      expect(controller.todaySummary.remainingMl, 2000);
      expect(controller.streakStats.currentStreak, 0);
      expect(controller.canUndo, isFalse);
    });

    test('adds water, updates summary, and supports undo', () async {
      await controller.addWater(250);
      expect(controller.todaySummary.totalMl, 250);
      expect(controller.todaySummary.remainingMl, 1750);
      expect(controller.canUndo, isTrue);

      final undone = await controller.undoLastAction();
      expect(undone, isTrue);
      expect(controller.todaySummary.totalMl, 0);
      expect(controller.canUndo, isFalse);
    });

    test('edits and deletes entries with single-step undo', () async {
      final entry = await controller.addWater(330, note: 'Bottle');
      final edited = entry.copyWith(amountMl: 500, note: 'Large bottle');
      await controller.updateEntry(edited);
      expect(controller.todaySummary.totalMl, 500);
      expect(controller.todayEntries.first.note, 'Large bottle');

      await controller.undoLastAction();
      expect(controller.todaySummary.totalMl, 330);

      await controller.deleteEntry(controller.todayEntries.first);
      expect(controller.todayEntries, isEmpty);

      await controller.undoLastAction();
      expect(controller.todayEntries, hasLength(1));
      expect(controller.todaySummary.totalMl, 330);
    });

    test('updates settings, recalculates streaks, and syncs reminders', () async {
      await controller.addWater(1500, timestamp: DateTime(2026, 11, 25, 12));
      await controller.addWater(1600, timestamp: DateTime(2026, 11, 26, 12));
      expect(controller.streakStats.currentStreak, 0);

      await controller.updateSettings(
        const HydraSettings(dailyGoalMl: 1500, remindersEnabled: false),
      );
      expect(controller.streakStats.currentStreak, 2);
      expect(notifications.cancelCount, greaterThan(0));
    });

    test('exports JSON/CSV and clearAllData wipes everything', () async {
      await controller.addWater(200);
      expect(controller.exportJson(), contains('"amountMl": 200'));
      expect(controller.exportCsv(), contains(',200,'));

      await controller.clearAllData();
      expect(controller.allEntries, isEmpty);
      expect(controller.settings, const HydraSettings());
      expect(controller.todaySummary.totalMl, 0);
    });
  });
}
