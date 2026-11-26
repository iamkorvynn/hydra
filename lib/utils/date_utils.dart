import 'package:intl/intl.dart';

/// Date and time helpers normalized to local calendar days.
abstract final class HydraDateUtils {
  static final DateFormat _timeFormat = DateFormat.jm();
  static final DateFormat _shortWeekdayFormat = DateFormat.E();
  static final DateFormat _monthDayFormat = DateFormat.MMMd();
  static final DateFormat _monthYearFormat = DateFormat.yMMMM();
  static final DateFormat _fullDayFormat = DateFormat.MMMEd();

  /// Returns midnight (00:00:00.000) of [dt] in local time.
  static DateTime startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Returns the final millisecond (23:59:59.999) of [dt]'s local day.
  static DateTime endOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);

  /// Canonical `YYYY-MM-DD` key for grouping entries by local day.
  static String dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a canonical `YYYY-MM-DD` key back into a local midnight [DateTime].
  static DateTime parseDayKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid day key: $key');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Whether [a] and [b] fall on the same local calendar date.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Returns an ascending list of [count] local midnight dates ending on [anchor].
  static List<DateTime> daysEndingAt(DateTime anchor, int count) {
    if (count <= 0) return const [];
    final end = startOfDay(anchor);
    return List<DateTime>.generate(
      count,
      (index) => DateTime(end.year, end.month, end.day - (count - 1 - index)),
    );
  }

  /// Returns calendar grid cells (Monday-first) covering the month of [year]/[month].
  static List<DateTime> monthGridDays(int year, int month) {
    final firstOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - DateTime.monday;
    final totalCells = ((leadingEmpty + daysInMonth) / 7).ceil() * 7;
    return List<DateTime>.generate(
      totalCells,
      (index) => DateTime(year, month, 1 - leadingEmpty + index),
    );
  }

  /// Formats [dt] as a localized time string (e.g. `8:05 AM`).
  static String formatTime(DateTime dt) => _timeFormat.format(dt);

  /// Formats [minutesSinceMidnight] (`0..1439`) as a localized time string.
  static String formatMinutesOfDay(int minutesSinceMidnight) {
    final clamped = minutesSinceMidnight.clamp(0, 1439);
    final dt = DateTime(2026, 1, 1, clamped ~/ 60, clamped % 60);
    return _timeFormat.format(dt);
  }

  /// Formats a short weekday name (e.g. `Thu`).
  static String formatShortWeekday(DateTime dt) =>
      _shortWeekdayFormat.format(dt);

  /// Formats month and day (e.g. `Nov 26`).
  static String formatMonthDay(DateTime dt) => _monthDayFormat.format(dt);

  /// Formats month and year (e.g. `November 2026`).
  static String formatMonthYear(DateTime dt) => _monthYearFormat.format(dt);

  /// Returns `Today`, `Yesterday`, or a compact weekday+date string.
  static String relativeDayLabel(DateTime date, DateTime now) {
    final today = startOfDay(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (isSameDay(date, today)) return 'Today';
    if (isSameDay(date, yesterday)) return 'Yesterday';
    return _fullDayFormat.format(date);
  }
}
