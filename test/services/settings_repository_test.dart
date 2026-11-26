import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late HydraDatabase dbHelper;
  late SettingsRepository repo;

  setUp(() {
    dbHelper = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    repo = SettingsRepository(dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('SettingsRepository', () {
    test('returns defaults when settings table is empty', () async {
      final loaded = await repo.loadSettings();
      expect(loaded, const HydraSettings());
    });

    test('saves and reloads customized settings', () async {
      const custom = HydraSettings(
        dailyGoalMl: 2600,
        bodyWeightKg: 74,
        remindersEnabled: false,
        reminderIntervalMinutes: 90,
        reminderStartMinutes: 420,
        reminderEndMinutes: 1290,
        inactivityReminderEnabled: true,
        inactivityHours: 4,
        themeMode: ThemeMode.dark,
      );
      await repo.saveSettings(custom);
      final loaded = await repo.loadSettings();
      expect(loaded, custom);
    });

    test('clears bodyWeightKg when updated to null', () async {
      await repo.saveSettings(const HydraSettings(bodyWeightKg: 70));
      await repo.saveSettings(const HydraSettings(bodyWeightKg: null));
      final loaded = await repo.loadSettings();
      expect(loaded.bodyWeightKg, isNull);
    });

    test('resetSettings restores defaults', () async {
      await repo.saveSettings(const HydraSettings(dailyGoalMl: 3000));
      await repo.resetSettings();
      expect(await repo.loadSettings(), const HydraSettings());
    });
  });
}
