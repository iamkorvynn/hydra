import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SettingsRepository reminder config matrix', () {
    for (final interval in [30, 60, 90, 120, 180]) {
      test('saves and reloads reminderIntervalMinutes=$interval', () async {
        final dbHelper = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final repo = SettingsRepository(dbHelper);
        await repo.saveSettings(
          HydraSettings(
            remindersEnabled: interval != 180,
            reminderIntervalMinutes: interval,
            reminderStartMinutes: 420,
            reminderEndMinutes: 1260,
            inactivityReminderEnabled: interval == 60,
            inactivityHours: 4,
          ),
        );
        final loaded = await repo.loadSettings();
        expect(loaded.reminderIntervalMinutes, interval);
        expect(loaded.reminderStartMinutes, 420);
        expect(loaded.reminderEndMinutes, 1260);
        await dbHelper.close();
      });
    }
  });
}
