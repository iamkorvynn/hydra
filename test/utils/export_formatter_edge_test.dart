import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/export_formatter.dart';

void main() {
  group('ExportFormatter edge cases', () {
    test('exports empty entry list cleanly in both JSON and CSV', () {
      final json = ExportFormatter.toJsonString(
        entries: const [],
        settings: const HydraSettings(),
      );
      expect(ExportFormatter.parseJsonEntries(json), isEmpty);

      final csv = ExportFormatter.toCsvString(const []);
      expect(csv.trim(), 'id,timestamp,amount_ml,note');
    });

    test('escapes newlines in CSV notes', () {
      final csv = ExportFormatter.toCsvString([
        WaterEntry(
          id: 1,
          amountMl: 200,
          timestamp: DateTime(2026, 11, 26, 8, 0),
          note: 'Line1\nLine2',
        ),
      ]);
      expect(csv, contains('"Line1\nLine2"'));
    });

    test('parseJsonEntries rejects non-object JSON or invalid JSON string', () {
      expect(
        () => ExportFormatter.parseJsonEntries('[1, 2, 3]'),
        throwsFormatException,
      );
      expect(
        () => ExportFormatter.parseJsonEntries('not json'),
        throwsFormatException,
      );
    });
  });
}
