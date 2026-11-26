import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/export_formatter.dart';

void main() {
  group('ExportFormatter', () {
    final entries = [
      WaterEntry(
        id: 1,
        amountMl: 250,
        timestamp: DateTime(2026, 11, 26, 8, 30),
        note: 'Morning, glass',
      ),
      WaterEntry(
        id: 2,
        amountMl: 500,
        timestamp: DateTime(2026, 11, 26, 12, 0),
        note: 'Bottle "A"',
      ),
    ];

    test('toJsonString and parseJsonEntries round-trip entries', () {
      final json = ExportFormatter.toJsonString(
        entries: entries,
        settings: const HydraSettings(),
        exportedAt: DateTime(2026, 11, 26, 15, 0),
      );
      expect(json, contains('"app": "Hydra"'));
      final parsed = ExportFormatter.parseJsonEntries(json);
      expect(parsed, entries);
    });

    test('toCsvString formats header and escapes commas and quotes', () {
      final csv = ExportFormatter.toCsvString(entries);
      final lines = csv.trim().split('\n');
      expect(lines.first, 'id,timestamp,amount_ml,note');
      expect(lines[1], contains('"Morning, glass"'));
      expect(lines[2], contains('"Bottle ""A"""'));
    });

    test('parseJsonEntries rejects malformed JSON object', () {
      expect(
        () => ExportFormatter.parseJsonEntries('{"foo": 1}'),
        throwsFormatException,
      );
    });
  });
}
