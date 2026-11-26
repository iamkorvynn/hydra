import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';

void main() {
  group('WaterEntry JSON round-trip matrix', () {
    for (final ml in [50, 150, 250, 330, 500, 750, 1200]) {
      test('round-trips $ml ml entry through toJson and fromJson', () {
        final entry = WaterEntry(
          id: ml,
          amountMl: ml,
          timestamp: DateTime(2026, 11, 26, 10, 15),
          note: 'Log $ml',
        );
        expect(WaterEntry.fromJson(entry.toJson()), entry);
      });
    }
  });
}
