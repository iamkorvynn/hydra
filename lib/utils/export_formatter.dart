import 'dart:convert';

import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/models/water_entry.dart';

/// Formats Hydra entries and settings into JSON or CSV for local backup/export.
abstract final class ExportFormatter {
  /// Formats [entries] and [settings] as pretty-printed JSON.
  static String toJsonString({
    required List<WaterEntry> entries,
    required HydraSettings settings,
    DateTime? exportedAt,
  }) {
    final payload = {
      'app': 'Hydra',
      'version': 1,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'settings': settings.toJson(),
      'entries': entries.map((e) => e.toJson()).toList(growable: false),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Formats [entries] as RFC 4180 CSV (`id,timestamp,amount_ml,note`).
  static String toCsvString(List<WaterEntry> entries) {
    final buffer = StringBuffer('id,timestamp,amount_ml,note\n');
    for (final entry in entries) {
      final idStr = entry.id?.toString() ?? '';
      final ts = entry.timestamp.toIso8601String();
      final amount = entry.amountMl.toString();
      final note = _escapeCsv(entry.note ?? '');
      buffer.writeln('$idStr,$ts,$amount,$note');
    }
    return buffer.toString();
  }

  static String _escapeCsv(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Parses exported JSON back into a list of [WaterEntry] objects.
  static List<WaterEntry> parseJsonEntries(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Expected a JSON object');
    }
    final list = decoded['entries'];
    if (list is! List) {
      throw const FormatException('Missing entries array');
    }
    return list
        .cast<Map<String, Object?>>()
        .map(WaterEntry.fromJson)
        .toList(growable: false);
  }
}
