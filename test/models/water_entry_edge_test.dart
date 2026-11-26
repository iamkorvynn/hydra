import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';

void main() {
  group('WaterEntry edge cases', () {
    test('toJson omits empty or null notes', () {
      final nullNote = WaterEntry(
        id: 1,
        amountMl: 200,
        timestamp: DateTime(2026, 11, 26, 8, 0),
      );
      final emptyNote = WaterEntry(
        id: 2,
        amountMl: 200,
        timestamp: DateTime(2026, 11, 26, 8, 0),
        note: '',
      );
      expect(nullNote.toJson().containsKey('note'), isFalse);
      expect(emptyNote.toJson().containsKey('note'), isFalse);
    });

    test('fromJson handles missing id and note gracefully', () {
      final decoded = WaterEntry.fromJson({
        'amountMl': 350,
        'timestamp': '2026-11-26T09:15:00.000',
      });
      expect(decoded.id, isNull);
      expect(decoded.amountMl, 350);
      expect(decoded.note, isNull);
    });

    test('fromMap converts num types for id, amount_ml, and timestamp_ms', () {
      final ts = DateTime(2026, 11, 26, 12, 30);
      final decoded = WaterEntry.fromMap({
        'id': 9,
        'amount_ml': 500.0,
        'timestamp_ms': ts.millisecondsSinceEpoch,
        'note': null,
      });
      expect(decoded.id, 9);
      expect(decoded.amountMl, 500);
      expect(decoded.timestamp, ts);
    });

    test('toString includes key fields for debugging', () {
      final entry = WaterEntry(
        id: 5,
        amountMl: 250,
        timestamp: DateTime(2026, 11, 26, 7, 0),
        note: 'Wake up',
      );
      expect(entry.toString(), contains('amountMl: 250'));
      expect(entry.toString(), contains('Wake up'));
    });

    test('inequality detects differing notes or timestamps', () {
      final base = WaterEntry(
        id: 1,
        amountMl: 250,
        timestamp: DateTime(2026, 11, 26, 8, 0),
        note: 'A',
      );
      expect(base, isNot(equals(base.copyWith(note: 'B'))));
      expect(
        base,
        isNot(equals(base.copyWith(timestamp: DateTime(2026, 11, 26, 8, 1)))),
      );
    });
  });
}
