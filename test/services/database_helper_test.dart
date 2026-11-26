import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('HydraDatabase', () {
    test('creates water_entries and settings tables empty on first open', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final db = await dbHelper.database;

      final entries = await db.query('water_entries');
      final settings = await db.query('settings');
      expect(entries, isEmpty);
      expect(settings, isEmpty);

      await dbHelper.close();
    });

    test('reuses open connection until closed', () async {
      final dbHelper = HydraDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final first = await dbHelper.database;
      final second = await dbHelper.database;
      expect(identical(first, second), isTrue);

      await dbHelper.close();
      expect(first.isOpen, isFalse);
    });
  });
}
