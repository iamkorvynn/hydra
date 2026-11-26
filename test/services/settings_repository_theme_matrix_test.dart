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

  group('SettingsRepository theme mode matrix', () {
    for (final mode in ThemeMode.values) {
      test('saves and reloads ThemeMode.${mode.name}', () async {
        final dbHelper = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final repo = SettingsRepository(dbHelper);
        await repo.saveSettings(HydraSettings(themeMode: mode));
        final loaded = await repo.loadSettings();
        expect(loaded.themeMode, mode);
        await dbHelper.close();
      });
    }
  });
}
