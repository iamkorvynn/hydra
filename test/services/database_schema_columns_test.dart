import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('HydraDatabase schema & indexes', () {
    test('water_entries table defines expected columns', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final db = await dbHelper.database;
      final columns = await db.rawQuery('PRAGMA table_info(water_entries)');
      final names = columns.map((c) => c['name'] as String).toList();
      expect(names, ['id', 'amount_ml', 'timestamp_ms', 'note']);
      await dbHelper.close();
    });

    test('settings table defines key and value columns', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final db = await dbHelper.database;
      final columns = await db.rawQuery('PRAGMA table_info(settings)');
      final names = columns.map((c) => c['name'] as String).toList();
      expect(names, ['key', 'value']);
      await dbHelper.close();
    });

    test('creates timestamp index on water_entries', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final db = await dbHelper.database;
      final indexes = await db.rawQuery('PRAGMA index_list(water_entries)');
      expect(
        indexes.any((i) => i['name'] == 'idx_water_entries_timestamp'),
        isTrue,
      );
      await dbHelper.close();
    });
  });
}
