import 'package:hydra/theme/hydra_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Builds Material 3 light and dark themes for Hydra (Fresh Aqua design system).
abstract final class HydraTheme {
  /// Light Material 3 theme with crisp mist-blue watery surfaces.
  static ThemeData light() => _buildTheme(
        colorScheme: HydraColors.lightScheme,
        scaffoldBackground: HydraColors.lightBackground,
        cardColor: HydraColors.lightSurface,
        chipBackground: HydraColors.lightSurfaceContainerLow,
        navBarColor: HydraColors.lightSurfaceContainerLow,
        navIndicatorColor: HydraColors.lightSecondaryContainer,
      );

  /// Dark-friendly Material 3 theme with deep oceanic slate surfaces.
  static ThemeData dark() => _buildTheme(
        colorScheme: HydraColors.darkScheme,
        scaffoldBackground: HydraColors.darkBackground,
        cardColor: HydraColors.darkSurface,
        chipBackground: HydraColors.darkSurfaceVariant,
        navBarColor: HydraColors.darkSurface,
        navIndicatorColor: HydraColors.deepOcean,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color chipBackground,
    required Color navBarColor,
    required Color navIndicatorColor,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final outlineColor = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : HydraColors.lightOutlineVariant.withValues(alpha: 0.45);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark
            ? HydraColors.darkSurface
            : HydraColors.lightSurfaceContainerLow,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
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
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: outlineColor),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: chipBackground.withValues(alpha: isDark ? 0.65 : 0.75),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineColor,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: navIndicatorColor,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark
                    ? HydraColors.skyWater
                    : HydraColors.lightOnSecondaryContainer)
                : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark
                    ? HydraColors.skyWater
                    : HydraColors.lightOnSecondaryContainer)
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
