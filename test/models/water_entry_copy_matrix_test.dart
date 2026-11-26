import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';

void main() {
  group('WaterEntry copyWith matrix', () {
    final base = WaterEntry(
      id: 10,
      amountMl: 250,
      timestamp: DateTime(2026, 11, 26, 8, 30),
      note: 'Morning',
    );

    for (final amount in [100, 200, 330, 500, 1000]) {
      test('updates amountMl to $amount while preserving other fields', () {
        final updated = base.copyWith(amountMl: amount);
        expect(updated.id, 10);
        expect(updated.amountMl, amount);
        expect(updated.timestamp, base.timestamp);
        expect(updated.note, 'Morning');
      });
    }
  });
}
