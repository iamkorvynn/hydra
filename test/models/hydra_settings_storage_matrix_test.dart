import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraSettings storage map matrix', () {
    for (final mode in ThemeMode.values) {
      test('round-trips ThemeMode.${mode.name} via storage map', () {
        final s = HydraSettings(themeMode: mode, dailyGoalMl: 2250);
        final decoded = HydraSettings.fromStorageMap(s.toStorageMap());
        expect(decoded.themeMode, mode);
        expect(decoded.dailyGoalMl, 2250);
      });
    }

    for (final interval in [30, 60, 90, 120, 180, 240]) {
      test('round-trips reminderIntervalMinutes=$interval', () {
        final s = HydraSettings(reminderIntervalMinutes: interval);
        final decoded = HydraSettings.fromStorageMap(s.toStorageMap());
        expect(decoded.reminderIntervalMinutes, interval);
      });
    }
  });
}
