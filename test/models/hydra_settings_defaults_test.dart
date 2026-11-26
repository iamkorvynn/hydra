import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraSettings defaults & constants', () {
    test('defaultDailyGoalMl is 2000 ml', () {
      expect(HydraSettings.defaultDailyGoalMl, 2000);
    });

    test('defaultQuickAddPresets matches 100/200/250/330/500 ml', () {
      expect(HydraSettings.defaultQuickAddPresets, [100, 200, 250, 330, 500]);
    });

    test('default waking window is 8:00 AM to 10:00 PM every 2 hours', () {
      expect(HydraSettings.defaultReminderStartMinutes, 480);
      expect(HydraSettings.defaultReminderEndMinutes, 1320);
      expect(HydraSettings.defaultReminderIntervalMinutes, 120);
    });

    test('default themeMode is system and inactivity reminder is off', () {
      const s = HydraSettings();
      expect(s.themeMode, ThemeMode.system);
      expect(s.inactivityReminderEnabled, isFalse);
      expect(s.inactivityHours, 3);
    });
  });
}
