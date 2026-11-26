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

  setUp(() async {
    dbHelper = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    repo = WaterRepository(dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('WaterRepository', () {
    test('starts completely empty with no seeded entries', () async {
      expect(await repo.getAllEntries(), isEmpty);
      expect(await repo.getLatestEntry(), isNull);
      expect(await repo.getDailyTotals(), isEmpty);
    });

    test('inserts, reads, updates, and deletes entries', () async {
      final t = DateTime(2026, 11, 26, 9, 0);
      final inserted = await repo.insertEntry(
        WaterEntry(amountMl: 250, timestamp: t, note: 'Morning'),
      );
      expect(inserted.id, isNotNull);

      final fetched = await repo.getEntryById(inserted.id!);
      expect(fetched, inserted);

      final updated = inserted.copyWith(amountMl: 350, note: 'Updated');
      await repo.updateEntry(updated);
      expect((await repo.getEntryById(inserted.id!))?.amountMl, 350);

      final deletedCount = await repo.deleteEntry(inserted.id!);
      expect(deletedCount, 1);
      expect(await repo.getEntryById(inserted.id!), isNull);
    });

    test('restoreEntry preserves original id after deletion', () async {
      final inserted = await repo.insertEntry(
        WaterEntry(amountMl: 500, timestamp: DateTime(2026, 11, 26, 10, 0)),
      );
      await repo.deleteEntry(inserted.id!);
      await repo.restoreEntry(inserted);

      final restored = await repo.getEntryById(inserted.id!);
      expect(restored, inserted);
    });

    test('getEntriesForDay and getDailyTotals group by local date', () async {
      await repo.insertEntry(
        WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 25, 22, 0)),
      );
      await repo.insertEntry(
        WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 26, 8, 0)),
      );
      await repo.insertEntry(
        WaterEntry(amountMl: 330, timestamp: DateTime(2026, 11, 26, 14, 0)),
      );

      final todayEntries = await repo.getEntriesForDay(DateTime(2026, 11, 26));
      expect(todayEntries, hasLength(2));
      expect(todayEntries.first.amountMl, 330);

      final totals = await repo.getDailyTotals();
      expect(totals['2026-11-25'], 200);
      expect(totals['2026-11-26'], 580);
    });

    test('clearAllEntries wipes all rows', () async {
      await repo.insertEntry(
        WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 26, 11, 0)),
      );
      await repo.clearAllEntries();
      expect(await repo.getAllEntries(), isEmpty);
    });
  });
}
