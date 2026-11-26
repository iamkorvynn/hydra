import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('WaterRepository delete matrix', () {
    test('returns 0 when deleting non-existent id', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final repo = WaterRepository(dbHelper);
      expect(await repo.deleteEntry(9999), 0);
      await dbHelper.close();
    });

    test('deletes specific row while leaving siblings intact', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final repo = WaterRepository(dbHelper);

      final a = await repo.insertEntry(
        WaterEntry(amountMl: 100, timestamp: DateTime(2026, 11, 26, 8)),
      );
      final b = await repo.insertEntry(
        WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 26, 9)),
      );
      final c = await repo.insertEntry(
        WaterEntry(amountMl: 300, timestamp: DateTime(2026, 11, 26, 10)),
      );

      expect(await repo.deleteEntry(b.id!), 1);
      final remaining = await repo.getAllEntries();
      expect(remaining.map((e) => e.id), [c.id, a.id]);
      await dbHelper.close();
    });
  });
}
