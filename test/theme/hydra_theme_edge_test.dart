import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraTheme & HydraColors edge cases', () {
    test('colorForRatio handles negative ratios as empty tier', () {
      expect(
        HydraColors.colorForRatio(-0.2),
        HydraColors.colorForRatio(0),
      );
      expect(
        HydraColors.colorForRatio(-1, brightness: Brightness.dark),
        HydraColors.colorForRatio(0, brightness: Brightness.dark),
      );
    });

    test('light and dark themes configure rounded cards and navigation bars', () {
      final light = HydraTheme.light();
      final dark = HydraTheme.dark();

      expect(light.cardTheme.elevation, 0);
      expect(dark.cardTheme.elevation, 0);
      expect(light.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(dark.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(
        light.navigationBarTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
    });
  });
}
