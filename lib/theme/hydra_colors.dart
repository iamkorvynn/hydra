import 'package:material_ui/material_ui.dart';

/// Water-inspired Material 3 color palette for Hydra (Fresh Aqua redesign).
abstract final class HydraColors {
  // Primary aquatic blues & teals
  static const Color deepOcean = Color(0xFF005F73);
  static const Color oceanBlue = Color(0xFF0A9396);
  static const Color aquaTeal = Color(0xFF2EC4B6);
  static const Color skyWater = Color(0xFF4CC9F0);
  static const Color mistBlue = Color(0xFFE0F7FA);
  static const Color crystalCyan = Color(0xFF94D2BD);

  // Stitch Fresh Aqua surface tokens (light)
  static const Color lightBackground = Color(0xFFEBFDFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFE1F8FB);
  static const Color lightSurfaceVariant = Color(0xFFDBF2F5);
  static const Color lightSurfaceContainerHigh = Color(0xFFD6ECEF);
  static const Color lightSurfaceContainerHighest = Color(0xFFD0E7EA);
  static const Color lightSecondaryContainer = Color(0xFF86F0F3);
  static const Color lightOnSecondaryContainer = Color(0xFF006E70);
  static const Color lightPrimaryFixed = Color(0xFFB2EBFF);
  static const Color lightPrimaryFixedDim = Color(0xFF8BD1E8);
  static const Color lightTertiaryFixed = Color(0xFF70F8E8);
  static const Color lightOnTertiaryFixed = Color(0xFF00201D);
  static const Color lightOutlineVariant = Color(0xFFBFC8CC);
  static const Color lightOnSurface = Color(0xFF091F21);
  static const Color lightOnSurfaceVariant = Color(0xFF3F484C);

  // Surface tokens (dark-friendly deep oceanic slate)
  static const Color darkBackground = Color(0xFF07161B);
  static const Color darkSurface = Color(0xFF0E242C);
  static const Color darkSurfaceVariant = Color(0xFF15323D);
  static const Color darkSurfaceContainerHigh = Color(0xFF1B3C49);

  // Semantic hydration progress tiers
  static const Color tierEmpty = Color(0xFF90A4AE);
  static const Color tierLow = Color(0xFF64B5F6);
  static const Color tierMid = Color(0xFF29B6F6);
  static const Color tierNear = Color(0xFF26C6DA);
  static const Color tierMet = Color(0xFF00BFA5);
  static const Color streakAmber = Color(0xFFFFB703);
  static const Color trendDown = Color(0xFFEF6C00);
  static const Color trendUp = Color(0xFF00BFA5);

  /// Light Material 3 [ColorScheme] anchored on Fresh Aqua ocean-teal tokens.
  static ColorScheme get lightScheme => ColorScheme.fromSeed(
        seedColor: deepOcean,
        brightness: Brightness.light,
        primary: deepOcean,
        onPrimary: Colors.white,
        primaryContainer: deepOcean,
        onPrimaryContainer: const Color(0xFF91D7EE),
        secondary: oceanBlue,
        onSecondary: Colors.white,
        secondaryContainer: lightSecondaryContainer,
        onSecondaryContainer: lightOnSecondaryContainer,
        tertiary: aquaTeal,
        onTertiary: Colors.white,
        surface: lightSurface,
        onSurface: lightOnSurface,
        onSurfaceVariant: lightOnSurfaceVariant,
        surfaceContainerLowest: lightSurface,
        surfaceContainerLow: lightSurfaceContainerLow,
        surfaceContainer: lightSurfaceVariant,
        surfaceContainerHigh: lightSurfaceContainerHigh,
        surfaceContainerHighest: lightSurfaceContainerHighest,
        outlineVariant: lightOutlineVariant,
      );

  /// Dark-friendly Material 3 [ColorScheme] anchored on luminous aqua.
  static ColorScheme get darkScheme => ColorScheme.fromSeed(
        seedColor: aquaTeal,
        brightness: Brightness.dark,
        primary: skyWater,
        secondary: aquaTeal,
        tertiary: crystalCyan,
        surface: darkSurface,
        surfaceContainerLowest: darkBackground,
        surfaceContainerLow: darkSurface,
        surfaceContainer: darkSurfaceVariant,
        surfaceContainerHigh: darkSurfaceContainerHigh,
        surfaceContainerHighest: const Color(0xFF224857),
      );

  /// Returns a semantic progress color for a completion [ratio] (0.0 to 1.0+).
  static Color colorForRatio(
    double ratio, {
    Brightness brightness = Brightness.light,
  }) {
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

  /// Returns an ocean-blue GitHub-style heatmap intensity color for [ratio].
  static Color heatmapColorForRatio(
    double ratio, {
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      if (ratio <= 0) return darkSurfaceVariant;
      if (ratio < 0.4) return const Color(0xFF144552);
      if (ratio < 0.7) return const Color(0xFF0A6B78);
      if (ratio < 1.0) return oceanBlue;
      return aquaTeal;
    }
    if (ratio <= 0) return lightSurfaceVariant;
    if (ratio < 0.4) return lightPrimaryFixed;
    if (ratio < 0.7) return lightPrimaryFixedDim;
    if (ratio < 1.0) return const Color(0xFF13677B);
    return deepOcean;
  }
}
