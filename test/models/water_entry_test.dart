import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';

void main() {
  group('WaterEntry', () {
    final sampleTime = DateTime(2026, 11, 26, 9, 30);

    test('serializes to and from SQLite map', () {
      final entry = WaterEntry(
        id: 7,
        amountMl: 250,
        timestamp: sampleTime,
        note: 'Morning glass',
      );
      final map = entry.toMap();
      final decoded = WaterEntry.fromMap(map);
      expect(decoded, entry);
      expect(decoded.id, 7);
      expect(decoded.amountMl, 250);
      expect(decoded.note, 'Morning glass');
    });

    test('serializes to and from JSON', () {
      final entry = WaterEntry(
        id: 12,
        amountMl: 330,
        timestamp: sampleTime,
        note: 'Post walk',
      );
      final json = entry.toJson();
      final decoded = WaterEntry.fromJson(json);
      expect(decoded, entry);
    });

    test('toMap omits id when null', () {
      final entry = WaterEntry(amountMl: 200, timestamp: sampleTime);
      final map = entry.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['amount_ml'], 200);
    });

    test('copyWith updates fields and supports clearing note or id', () {
      final entry = WaterEntry(
        id: 3,
        amountMl: 500,
        timestamp: sampleTime,
        note: 'Bottle',
      );
      final modified = entry.copyWith(
        amountMl: 450,
        clearId: true,
        clearNote: true,
      );
      expect(modified.id, isNull);
      expect(modified.amountMl, 450);
      expect(modified.note, isNull);
      expect(modified.timestamp, sampleTime);
    });

    test('equality and hashCode compare all fields', () {
      final a = WaterEntry(id: 1, amountMl: 250, timestamp: sampleTime);
      final b = WaterEntry(id: 1, amountMl: 250, timestamp: sampleTime);
      final c = WaterEntry(id: 2, amountMl: 250, timestamp: sampleTime);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });
  });
}
