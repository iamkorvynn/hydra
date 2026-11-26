import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/utils/date_utils.dart';

/// SQLite repository for [WaterEntry] records.
class WaterRepository {
  WaterRepository(this._database);

  final HydraDatabase _database;

  static const String _table = 'water_entries';

  /// Inserts [entry] and returns the persisted record with its generated [id].
  Future<WaterEntry> insertEntry(WaterEntry entry) async {
    final db = await _database.database;
    final values = entry.copyWith(clearId: true).toMap();
    final id = await db.insert(_table, values);
    return entry.copyWith(id: id);
  }

  /// Inserts multiple [entries] in a single SQLite transaction.
  Future<int> insertEntries(List<WaterEntry> entries) async {
    if (entries.isEmpty) return 0;
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final entry in entries) {
        await txn.insert(_table, entry.copyWith(clearId: true).toMap());
      }
    });
    return entries.length;
  }

  /// Inserts [entry] preserving an explicit [WaterEntry.id] (used for undo).
  Future<WaterEntry> restoreEntry(WaterEntry entry) async {
    final db = await _database.database;
    if (entry.id == null) {
      return insertEntry(entry);
    }
    await db.insert(_table, entry.toMap());
    return entry;
  }

  /// Updates an existing [entry] matched by [WaterEntry.id].
  Future<int> updateEntry(WaterEntry entry) async {
    if (entry.id == null) {
      throw ArgumentError('Cannot update WaterEntry without an id');
    }
    final db = await _database.database;
    return db.update(
      _table,
      {
        'amount_ml': entry.amountMl,
        'timestamp_ms': entry.timestamp.millisecondsSinceEpoch,
        'note': entry.note,
      },
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// Deletes the entry with [id] and returns the count of deleted rows.
  Future<int> deleteEntry(int id) async {
    final db = await _database.database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// Fetches a single entry by [id], or null if not found.
  Future<WaterEntry?> getEntryById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WaterEntry.fromMap(rows.first);
  }

  /// Returns all entries recorded on [day], newest first.
  Future<List<WaterEntry>> getEntriesForDay(DateTime day) async {
    final startMs = HydraDateUtils.startOfDay(day).millisecondsSinceEpoch;
    final endMs = HydraDateUtils.endOfDay(day).millisecondsSinceEpoch;
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'timestamp_ms >= ? AND timestamp_ms <= ?',
      whereArgs: [startMs, endMs],
      orderBy: 'timestamp_ms DESC, id DESC',
    );
    return rows.map(WaterEntry.fromMap).toList(growable: false);
  }

  /// Returns entries between [start] and [end] inclusive, oldest first.
  Future<List<WaterEntry>> getEntriesInRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'timestamp_ms >= ? AND timestamp_ms <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'timestamp_ms ASC, id ASC',
    );
    return rows.map(WaterEntry.fromMap).toList(growable: false);
  }

  /// Returns the most recent [limit] entries across all days.
  Future<List<WaterEntry>> getRecentEntries({int limit = 15}) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      orderBy: 'timestamp_ms DESC, id DESC',
      limit: limit,
    );
    return rows.map(WaterEntry.fromMap).toList(growable: false);
  }

  /// Returns every logged entry ordered newest first.
  Future<List<WaterEntry>> getAllEntries() async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      orderBy: 'timestamp_ms DESC, id DESC',
    );
    return rows.map(WaterEntry.fromMap).toList(growable: false);
  }

  /// Returns the most recently logged entry, or null if empty.
  Future<WaterEntry?> getLatestEntry() async {
    final recent = await getRecentEntries(limit: 1);
    return recent.isEmpty ? null : recent.first;
  }

  /// Aggregates total ml consumed per local `YYYY-MM-DD` day key.
  Future<Map<String, int>> getDailyTotals() async {
    final entries = await getAllEntries();
    final totals = <String, int>{};
    for (final entry in entries) {
      final key = HydraDateUtils.dayKey(entry.timestamp);
      totals[key] = (totals[key] ?? 0) + entry.amountMl;
    }
    return totals;
  }

  /// Deletes all water intake records.
  Future<void> clearAllEntries() async {
    final db = await _database.database;
    await db.delete(_table);
  }
}
