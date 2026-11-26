/// Input validation rules for water entries, goals, and reminder settings.
abstract final class HydraValidation {
  static const int minAmountMl = 1;
  static const int maxAmountMl = 5000;
  static const int minDailyGoalMl = 500;
  static const int maxDailyGoalMl = 10000;
  static const double minBodyWeightKg = 20.0;
  static const double maxBodyWeightKg = 300.0;
  static const int maxNoteLength = 80;
  static const int minReminderIntervalMinutes = 15;
  static const int maxReminderIntervalMinutes = 720;

  /// Validates a custom water volume input in milliliters.
  static String? validateAmountMl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an amount in ml';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < minAmountMl || parsed > maxAmountMl) {
      return 'Enter between $minAmountMl and $maxAmountMl ml';
    }
    return null;
  }

  /// Validates a daily hydration goal input in milliliters.
  static String? validateDailyGoalMl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a daily goal in ml';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < minDailyGoalMl || parsed > maxDailyGoalMl) {
      return 'Goal must be $minDailyGoalMl–$maxDailyGoalMl ml';
    }
    return null;
  }

  /// Validates an optional or required body weight input in kilograms.
  static String? validateBodyWeightKg(String? raw, {bool required = false}) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Enter your weight in kg' : null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return 'Enter a valid number';
    }
    if (parsed < minBodyWeightKg || parsed > maxBodyWeightKg) {
      return 'Weight must be ${minBodyWeightKg.toInt()}–${maxBodyWeightKg.toInt()} kg';
    }
    return null;
  }

  /// Validates an optional entry note.
  static String? validateNote(String? raw) {
    if (raw == null) return null;
    if (raw.trim().length > maxNoteLength) {
      return 'Note must be $maxNoteLength characters or fewer';
    }
    return null;
  }

  /// Checks that reminder start and end minutes form a valid daytime range.
  static bool isValidReminderWindow(int startMinutes, int endMinutes) {
    return startMinutes >= 0 &&
        endMinutes < 24 * 60 &&
        endMinutes > startMinutes;
  }

  /// Checks that a reminder interval in minutes is within supported bounds.
  static bool isValidReminderInterval(int minutes) {
    return minutes >= minReminderIntervalMinutes &&
        minutes <= maxReminderIntervalMinutes;
  }
}
