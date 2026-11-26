import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('WaterRepository update matrix', () {
    for (final targetAmount in [150, 300, 450, 750]) {
      test('updates persisted entry amount to $targetAmount ml', () async {
        final dbHelper = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final repo = WaterRepository(dbHelper);

        final inserted = await repo.insertEntry(
          WaterEntry(amountMl: 250, timestamp: DateTime(2026, 11, 26, 9)),
        );
        final rows = await repo.updateEntry(
          inserted.copyWith(amountMl: targetAmount, note: 'Edited $targetAmount'),
        );
        expect(rows, 1);

        final loaded = await repo.getEntryById(inserted.id!);
        expect(loaded?.amountMl, targetAmount);
        expect(loaded?.note, 'Edited $targetAmount');
        await dbHelper.close();
      });
    }
  });
}
