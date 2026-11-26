import 'package:hydra/theme/hydra_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Builds Material 3 light and dark themes for Hydra.
abstract final class HydraTheme {
  /// Light Material 3 theme with crisp watery surfaces.
  static ThemeData light() => _buildTheme(
        colorScheme: HydraColors.lightScheme,
        scaffoldBackground: HydraColors.lightBackground,
        cardColor: HydraColors.lightSurface,
        chipBackground: HydraColors.lightSurfaceVariant,
      );

  /// Dark-friendly Material 3 theme with deep oceanic slate surfaces.
  static ThemeData dark() => _buildTheme(
        colorScheme: HydraColors.darkScheme,
        scaffoldBackground: HydraColors.darkBackground,
        cardColor: HydraColors.darkSurface,
        chipBackground: HydraColors.darkSurfaceVariant,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color chipBackground,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final outlineColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : HydraColors.deepOcean.withValues(alpha: 0.10);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outlineColor),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: chipBackground,
        side: BorderSide(color: outlineColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: chipBackground.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        elevation: 2,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
