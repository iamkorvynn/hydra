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

  group('WaterRepository range and ordering queries', () {
    test('getEntriesInRange returns ascending chronological entries', () async {
      await repo.insertEntry(
        WaterEntry(amountMl: 300, timestamp: DateTime(2026, 11, 26, 15, 0)),
      );
      await repo.insertEntry(
        WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 24, 9, 0)),
      );
      await repo.insertEntry(
        WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 25, 12, 0)),
      );

      final range = await repo.getEntriesInRange(
        DateTime(2026, 11, 24, 0, 0),
        DateTime(2026, 11, 25, 23, 59),
      );
      expect(range.map((e) => e.amountMl), [200, 250]);
    });

    test('getRecentEntries respects limit and newest-first order', () async {
      for (var i = 1; i <= 5; i++) {
        await repo.insertEntry(
          WaterEntry(
            amountMl: i * 100,
            timestamp: DateTime(2026, 11, 26, 8 + i),
          ),
        );
      }

      final recent = await repo.getRecentEntries(limit: 2);
      expect(recent.map((e) => e.amountMl), [500, 400]);

      final latest = await repo.getLatestEntry();
      expect(latest?.amountMl, 500);
    });

    test('updateEntry throws ArgumentError when id is null', () async {
      expect(
        () => repo.updateEntry(
          WaterEntry(amountMl: 100, timestamp: DateTime(2026, 11, 26)),
        ),
        throwsArgumentError,
      );
    });
  });
}
