import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Manages the local SQLite database connection and schema for Hydra.
class HydraDatabase {
  HydraDatabase({
    this.databaseFactoryOverride,
    this.databasePath,
  });

  final DatabaseFactory? databaseFactoryOverride;
  final String? databasePath;

  Database? _db;

  /// Returns the open SQLite [Database], initializing schema on first open.
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    final factory = databaseFactoryOverride ?? sqfliteDatabaseFactory;
    final path = databasePath ?? p.join(await getDatabasesPath(), 'hydra.db');

    _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: _onCreate,
      ),
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE water_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount_ml INTEGER NOT NULL,
        timestamp_ms INTEGER NOT NULL,
        note TEXT
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_water_entries_timestamp
      ON water_entries (timestamp_ms DESC)
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Closes the database handle if currently open.
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }
}

/// Default `sqflite` factory exposed for dependency injection.
DatabaseFactory get sqfliteDatabaseFactory => databaseFactory;
