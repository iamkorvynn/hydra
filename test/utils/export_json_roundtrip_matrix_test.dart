import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/export_formatter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ExportFormatter JSON round-trip matrix', () {
    test('preserves unicode notes and multiple entries', () {
      final entries = [
        WaterEntry(
          id: 1,
          amountMl: 250,
          timestamp: DateTime(2026, 11, 26, 8, 15),
          note: 'Morning glass 💧',
        ),
        WaterEntry(
          id: 2,
          amountMl: 500,
          timestamp: DateTime(2026, 11, 26, 14, 45),
          note: 'Post-workout',
        ),
      ];
      final json = ExportFormatter.toJsonString(
        entries: entries,
        settings: const HydraSettings(
          dailyGoalMl: 2500,
          themeMode: ThemeMode.dark,
        ),
        exportedAt: DateTime(2026, 11, 26, 20, 0),
      );
      expect(json, contains('"dailyGoalMl": 2500'));
      expect(json, contains('"themeMode": "dark"'));

      final parsed = ExportFormatter.parseJsonEntries(json);
      expect(parsed, entries);
    });
  });
}
