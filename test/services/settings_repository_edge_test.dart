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

  group('SettingsRepository persistence edge cases', () {
    test('persists custom quickAddPresets and themeMode across reloads', () async {
      const updated = HydraSettings(
        dailyGoalMl: 2750,
        quickAddPresets: [120, 240, 360, 480, 600],
        themeMode: ThemeMode.light,
      );
      await repo.saveSettings(updated);

      final reloaded = await repo.loadSettings();
      expect(reloaded.dailyGoalMl, 2750);
      expect(reloaded.quickAddPresets, [120, 240, 360, 480, 600]);
      expect(reloaded.themeMode, ThemeMode.light);
    });

    test('overwrites previous settings cleanly on consecutive saves', () async {
      await repo.saveSettings(const HydraSettings(dailyGoalMl: 1800, inactivityHours: 2));
      await repo.saveSettings(const HydraSettings(dailyGoalMl: 3200, inactivityHours: 5));

      final loaded = await repo.loadSettings();
      expect(loaded.dailyGoalMl, 3200);
      expect(loaded.inactivityHours, 5);
    });
  });
}
