import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('WaterRepository daily totals aggregation', () {
    test('sums multiple entries across multiple days accurately', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final repo = WaterRepository(dbHelper);

      await repo.insertEntries([
        WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 24, 9)),
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 24, 15)),
        WaterEntry(amountMl: 330, timestamp: DateTime(2026, 11, 25, 11)),
        WaterEntry(amountMl: 1000, timestamp: DateTime(2026, 11, 26, 10)),
        WaterEntry(amountMl: 1000, timestamp: DateTime(2026, 11, 26, 18)),
      ]);

      final totals = await repo.getDailyTotals();
      expect(totals['2026-11-24'], 750);
      expect(totals['2026-11-25'], 330);
      expect(totals['2026-11-26'], 2000);
      await dbHelper.close();
    });
  });
}
