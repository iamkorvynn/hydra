import 'package:flutter/foundation.dart';

/// Represents a single logged water intake event.
@immutable
class WaterEntry {
  const WaterEntry({
    this.id,
    required this.amountMl,
    required this.timestamp,
    this.note,
  });

  /// Database row ID, or null if not yet persisted.
  final int? id;

  /// Volume of water consumed in milliliters.
  final int amountMl;

  /// Local timestamp when the water was logged.
  final DateTime timestamp;

  /// Optional short note attached by the user.
  final String? note;

  /// Creates a modified copy of this entry.
  WaterEntry copyWith({
    int? id,
    bool clearId = false,
    int? amountMl,
    DateTime? timestamp,
    String? note,
    bool clearNote = false,
  }) {
    return WaterEntry(
      id: clearId ? null : (id ?? this.id),
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  /// Serializes this entry for SQLite storage.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'amount_ml': amountMl,
      'timestamp_ms': timestamp.millisecondsSinceEpoch,
      'note': note,
    };
  }

  /// Reconstructs an entry from a SQLite row map.
  factory WaterEntry.fromMap(Map<String, Object?> map) {
    return WaterEntry(
      id: map['id'] as int?,
      amountMl: (map['amount_ml'] as num).toInt(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestamp_ms'] as num).toInt(),
      ),
      note: map['note'] as String?,
    );
  }

  /// Serializes this entry for JSON export.
  Map<String, Object?> toJson() {
    return {
      if (id != null) 'id': id,
      'amountMl': amountMl,
      'timestamp': timestamp.toIso8601String(),
      if (note != null && note!.isNotEmpty) 'note': note,
    };
  }

  /// Parses an entry from exported JSON.
  factory WaterEntry.fromJson(Map<String, Object?> json) {
    return WaterEntry(
      id: (json['id'] as num?)?.toInt(),
      amountMl: (json['amountMl'] as num).toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WaterEntry &&
        other.id == id &&
        other.amountMl == amountMl &&
        other.timestamp.millisecondsSinceEpoch ==
            timestamp.millisecondsSinceEpoch &&
        other.note == note;
  }

  @override
  int get hashCode =>
      Object.hash(id, amountMl, timestamp.millisecondsSinceEpoch, note);

  @override
  String toString() =>
      'WaterEntry(id: $id, amountMl: $amountMl, timestamp: $timestamp, note: $note)';
}
