import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late HydraDatabase dbHelper;
  late WaterRepository repo;

  setUp(() {
    dbHelper = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    repo = WaterRepository(dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('WaterRepository batch insert', () {
    test('insertEntries inserts empty list as no-op returning 0', () async {
      expect(await repo.insertEntries(const []), 0);
      expect(await repo.getAllEntries(), isEmpty);
    });

    test('insertEntries persists multiple entries in a single transaction', () async {
      final batch = [
        WaterEntry(
          id: 99,
          amountMl: 200,
          timestamp: DateTime(2026, 11, 24, 9, 0),
          note: 'First',
        ),
        WaterEntry(
          id: 100,
          amountMl: 350,
          timestamp: DateTime(2026, 11, 25, 14, 0),
          note: 'Second',
        ),
      ];
      final count = await repo.insertEntries(batch);
      expect(count, 2);

      final stored = await repo.getAllEntries();
      expect(stored, hasLength(2));
      expect(stored.first.amountMl, 350);
      expect(stored.last.amountMl, 200);
    });
  });
}
