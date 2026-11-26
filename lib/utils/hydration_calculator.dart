import 'package:hydra/models/daily_summary.dart';
import 'package:intl/intl.dart';

/// Semantic progress tier for a day's water intake.
enum CompletionTier { empty, low, mid, near, met }

/// Hydration formulas, formatting, and status helpers.
abstract final class HydraCalculator {
  static final NumberFormat _intFormat = NumberFormat('#,##0');

  /// Standard recommendation multiplier: 35 ml per kg of body weight.
  static const double mlPerKg = 35.0;

  /// Computes a suggested daily goal in ml from [weightKg] (`35 ml/kg`),
  /// rounded to the nearest 50 ml and clamped to `[1200, 5000]`.
  static int recommendedGoalFromWeight(double weightKg) {
    final raw = weightKg * mlPerKg;
    final rounded = (raw / 50).round() * 50;
    return rounded.clamp(1200, 5000);
  }

  /// Maps a [DailySummary] to a discrete completion tier.
  static CompletionTier completionTier(DailySummary summary) {
    if (summary.totalMl <= 0) return CompletionTier.empty;
    final ratio = summary.progressRatio;
    if (ratio < 0.5) return CompletionTier.low;
    if (ratio < 0.8) return CompletionTier.mid;
    if (ratio < 1.0) return CompletionTier.near;
    return CompletionTier.met;
  }

  /// Human-readable status summary for the dashboard progress card.
  static String statusText(DailySummary summary) {
    if (summary.isGoalMet) {
      if (summary.overflowMl > 0) {
        return 'Goal met • +${formatMl(summary.overflowMl)} extra';
      }
      return 'Daily goal met!';
    }
    return '${formatMl(summary.remainingMl)} to go';
  }

  /// Formats milliliters with thousands separator (e.g. `2,000 ml`).
  static String formatMl(int ml) => '${_intFormat.format(ml)} ml';

  /// Formats milliliters as compact liters when `>= 1000` (e.g. `2.1 L`).
  static String formatCompactVolume(int ml) {
    if (ml >= 1000) {
      return '${(ml / 1000).toStringAsFixed(1)} L';
    }
    return '$ml ml';
  }

  /// Estimates remaining standard glasses (default 250 ml) needed for [summary].
  static int remainingGlasses(DailySummary summary, {int glassSizeMl = 250}) {
    if (summary.remainingMl <= 0 || glassSizeMl <= 0) return 0;
    return (summary.remainingMl / glassSizeMl).ceil();
  }

  /// Formats a streak length as singular or plural days.
  static String formatStreakText(int days) =>
      days == 1 ? '1 day' : '$days days';
}
