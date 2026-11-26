import 'package:material_ui/material_ui.dart';

/// Water-inspired Material 3 color palette for Hydra.
abstract final class HydraColors {
  // Primary aquatic blues & teals
  static const Color deepOcean = Color(0xFF005F73);
  static const Color oceanBlue = Color(0xFF0A9396);
  static const Color aquaTeal = Color(0xFF2EC4B6);
  static const Color skyWater = Color(0xFF4CC9F0);
  static const Color mistBlue = Color(0xFFE0F7FA);
  static const Color crystalCyan = Color(0xFF94D2BD);

  // Surface tokens (light)
  static const Color lightBackground = Color(0xFFF3FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE3F2F6);

  // Surface tokens (dark-friendly deep slate-teal)
  static const Color darkBackground = Color(0xFF09151B);
  static const Color darkSurface = Color(0xFF0F2028);
  static const Color darkSurfaceVariant = Color(0xFF172E39);

  // Semantic hydration progress tiers
  static const Color tierEmpty = Color(0xFF90A4AE);
  static const Color tierLow = Color(0xFF64B5F6);
  static const Color tierMid = Color(0xFF29B6F6);
  static const Color tierNear = Color(0xFF26C6DA);
  static const Color tierMet = Color(0xFF00BFA5);
  static const Color streakAmber = Color(0xFFFFB703);
  static const Color trendDown = Color(0xFFEF6C00);
  static const Color trendUp = Color(0xFF00BFA5);

  /// Light Material 3 [ColorScheme] anchored on aquatic blue-teal.
  static ColorScheme get lightScheme => ColorScheme.fromSeed(
        seedColor: oceanBlue,
        brightness: Brightness.light,
        primary: deepOcean,
        secondary: oceanBlue,
        tertiary: aquaTeal,
        surface: lightSurface,
      );

  /// Dark-friendly Material 3 [ColorScheme] anchored on luminous aqua.
  static ColorScheme get darkScheme => ColorScheme.fromSeed(
        seedColor: aquaTeal,
        brightness: Brightness.dark,
        primary: skyWater,
        secondary: aquaTeal,
        tertiary: crystalCyan,
        surface: darkSurface,
      );

  /// Returns a semantic progress color for a completion [ratio] (0.0 to 1.0+).
  static Color colorForRatio(double ratio, {Brightness brightness = Brightness.light}) {
    if (ratio <= 0) {
      return brightness == Brightness.dark
          ? const Color(0xFF27404D)
          : const Color(0xFFDCEBF0);
    }
    if (ratio < 0.5) return tierLow;
    if (ratio < 0.8) return tierMid;
    if (ratio < 1.0) return tierNear;
    return tierMet;
  }
}
