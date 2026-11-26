import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('WaterRepository day boundary isolation', () {
    test('separates 23:59:59 entry from 00:00:00 next-day entry', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final repo = WaterRepository(dbHelper);

      await repo.insertEntry(
        WaterEntry(
          amountMl: 200,
          timestamp: DateTime(2026, 11, 25, 23, 59, 59, 999),
        ),
      );
      await repo.insertEntry(
        WaterEntry(
          amountMl: 300,
          timestamp: DateTime(2026, 11, 26, 0, 0, 0, 0),
        ),
      );

      final nov25 = await repo.getEntriesForDay(DateTime(2026, 11, 25));
      final nov26 = await repo.getEntriesForDay(DateTime(2026, 11, 26));
      expect(nov25.map((e) => e.amountMl), [200]);
      expect(nov26.map((e) => e.amountMl), [300]);

      await dbHelper.close();
    });
  });
}
