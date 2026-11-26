import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite key-value repository for [HydraSettings].
class SettingsRepository {
  SettingsRepository(this._database);

  final HydraDatabase _database;
  static const String _table = 'settings';

  /// Loads persisted settings, falling back to defaults when empty.
  Future<HydraSettings> loadSettings() async {
    final db = await _database.database;
    final rows = await db.query(_table);
    if (rows.isEmpty) {
      return const HydraSettings();
    }
    final map = <String, String>{};
    for (final row in rows) {
      final key = row['key'] as String?;
      final value = row['value'] as String?;
      if (key != null && value != null) {
        map[key] = value;
      }
    }
    return HydraSettings.fromStorageMap(map);
  }

  /// Persists all fields of [settings] atomically.
  Future<void> saveSettings(HydraSettings settings) async {
    final db = await _database.database;
    final entries = settings.toStorageMap();
    await db.transaction((txn) async {
      if (settings.bodyWeightKg == null) {
        await txn.delete(
          _table,
          where: 'key = ?',
          whereArgs: ['body_weight_kg'],
        );
      }
      for (final item in entries.entries) {
        await txn.insert(
          _table,
          {'key': item.key, 'value': item.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Deletes all saved settings, reverting to defaults.
  Future<void> resetSettings() async {
    final db = await _database.database;
    await db.delete(_table);
  }
}
