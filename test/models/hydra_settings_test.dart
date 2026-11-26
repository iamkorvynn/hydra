import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraSettings', () {
    test('defaults match Hydra spec', () {
      const settings = HydraSettings();
      expect(settings.dailyGoalMl, 2000);
      expect(settings.bodyWeightKg, isNull);
      expect(settings.remindersEnabled, isTrue);
      expect(settings.reminderIntervalMinutes, 120);
      expect(settings.reminderStartMinutes, 480);
      expect(settings.reminderEndMinutes, 1320);
      expect(settings.inactivityReminderEnabled, isFalse);
      expect(settings.inactivityHours, 3);
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.quickAddPresets, [100, 200, 250, 330, 500]);
    });

    test('storage map round-trip preserves all values', () {
      const original = HydraSettings(
        dailyGoalMl: 2450,
        bodyWeightKg: 70.5,
        remindersEnabled: false,
        reminderIntervalMinutes: 90,
        reminderStartMinutes: 420,
        reminderEndMinutes: 1260,
        inactivityReminderEnabled: true,
        inactivityHours: 4,
        themeMode: ThemeMode.dark,
        quickAddPresets: [150, 250, 500],
      );
      final map = original.toStorageMap();
      final decoded = HydraSettings.fromStorageMap(map);
      expect(decoded, original);
    });

    test('fromStorageMap falls back gracefully on invalid values', () {
      final decoded = HydraSettings.fromStorageMap({
        'daily_goal_ml': 'bad',
        'body_weight_kg': 'nan',
        'theme_mode': 'nonexistent',
        'quick_add_presets': 'invalid, -5',
      });
      expect(decoded.dailyGoalMl, HydraSettings.defaultDailyGoalMl);
      expect(decoded.bodyWeightKg, isNull);
      expect(decoded.themeMode, ThemeMode.system);
      expect(decoded.quickAddPresets, HydraSettings.defaultQuickAddPresets);
    });

    test('copyWith clears bodyWeightKg when requested', () {
      const settings = HydraSettings(bodyWeightKg: 68);
      final cleared = settings.copyWith(clearBodyWeight: true);
      expect(cleared.bodyWeightKg, isNull);
    });

    test('toJson exports expected keys', () {
      const settings = HydraSettings(bodyWeightKg: 72);
      final json = settings.toJson();
      expect(json['dailyGoalMl'], 2000);
      expect(json['bodyWeightKg'], 72);
      expect(json['quickAddPresets'], [100, 200, 250, 330, 500]);
    });
  });
}
