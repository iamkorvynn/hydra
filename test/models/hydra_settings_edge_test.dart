import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraSettings edge cases', () {
    test('storage map omits body_weight_kg when null', () {
      const settings = HydraSettings();
      expect(settings.toStorageMap().containsKey('body_weight_kg'), isFalse);
    });

    test('fromStorageMap parses light and dark theme modes accurately', () {
      final light = HydraSettings.fromStorageMap({'theme_mode': 'light'});
      final dark = HydraSettings.fromStorageMap({'theme_mode': 'dark'});
      expect(light.themeMode, ThemeMode.light);
      expect(dark.themeMode, ThemeMode.dark);
    });

    test('fromStorageMap ignores zero and negative quick add presets', () {
      final decoded = HydraSettings.fromStorageMap({
        'quick_add_presets': '0, 150, -20, 300, abc',
      });
      expect(decoded.quickAddPresets, [150, 300]);
    });

    test('equality compares quickAddPresets element-by-element', () {
      const a = HydraSettings(quickAddPresets: [100, 200, 300]);
      const b = HydraSettings(quickAddPresets: [100, 200, 300]);
      const c = HydraSettings(quickAddPresets: [100, 250, 300]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('copyWith preserves bodyWeightKg unless clearBodyWeight is true', () {
      const settings = HydraSettings(bodyWeightKg: 65.5);
      final updatedGoal = settings.copyWith(dailyGoalMl: 2300);
      expect(updatedGoal.bodyWeightKg, 65.5);
      expect(updatedGoal.dailyGoalMl, 2300);
    });
  });
}
