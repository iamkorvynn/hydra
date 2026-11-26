import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/utils/export_formatter.dart';

void main() {
  group('ExportFormatter CSV escaping matrix', () {
    test('leaves plain alphanumeric notes unquoted', () {
      final csv = ExportFormatter.toCsvString([
        WaterEntry(
          id: 1,
          amountMl: 250,
          timestamp: DateTime(2026, 11, 26, 9),
          note: 'PlainNote',
        ),
      ]);
      expect(csv, contains(',250,PlainNote'));
    });

    test('quotes notes with commas, quotes, or null ids cleanly', () {
      final csv = ExportFormatter.toCsvString([
        WaterEntry(
          amountMl: 300,
          timestamp: DateTime(2026, 11, 26, 10),
          note: 'Cold, "iced" water',
        ),
      ]);
      expect(csv, contains(',300,"Cold, ""iced"" water"'));
    });
  });
}
