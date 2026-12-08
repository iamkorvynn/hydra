import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_theme.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HydraColors', () {
    test('lightScheme uses light brightness', () {
      expect(HydraColors.lightScheme.brightness, Brightness.light);
      expect(HydraColors.deepOcean, const Color(0xFF005F73));
      expect(HydraColors.oceanBlue, const Color(0xFF0A9396));
      expect(HydraColors.aquaTeal, const Color(0xFF2EC4B6));
      expect(HydraColors.skyWater, const Color(0xFF4CC9F0));
      expect(HydraColors.mistBlue, const Color(0xFFE0F7FA));
      expect(HydraColors.crystalCyan, const Color(0xFF94D2BD));
    });

    test('darkScheme uses dark brightness', () {
      expect(HydraColors.darkScheme.brightness, Brightness.dark);
    });

    test('heatmapColorForRatio maps light and dark intensities', () {
      expect(
        HydraColors.heatmapColorForRatio(0),
        HydraColors.lightSurfaceVariant,
      );
      expect(
        HydraColors.heatmapColorForRatio(0.25),
        HydraColors.lightPrimaryFixed,
      );
      expect(
        HydraColors.heatmapColorForRatio(0.55),
        HydraColors.lightPrimaryFixedDim,
      );
      expect(
        HydraColors.heatmapColorForRatio(1.0),
        HydraColors.deepOcean,
      );
      expect(
        HydraColors.heatmapColorForRatio(1.0, brightness: Brightness.dark),
        HydraColors.aquaTeal,
      );
    });

    test('colorForRatio maps tiers across thresholds', () {
      final lightEmpty = HydraColors.colorForRatio(0);
      final darkEmpty = HydraColors.colorForRatio(0, brightness: Brightness.dark);
      expect(lightEmpty, isNot(equals(darkEmpty)));
      expect(HydraColors.colorForRatio(0.25), HydraColors.tierLow);
      expect(HydraColors.colorForRatio(0.60), HydraColors.tierMid);
      expect(HydraColors.colorForRatio(0.90), HydraColors.tierNear);
      expect(HydraColors.colorForRatio(1.0), HydraColors.tierMet);
      expect(HydraColors.colorForRatio(1.4), HydraColors.tierMet);
    });
  });

  group('HydraTypography', () {
    test('numeric styles enable tabular figures', () {
      expect(
        HydraTypography.ringValue.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        HydraTypography.statValue.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });
  });

  group('HydraTheme', () {
    test('light theme enables Material 3 and aquatic scaffold color', () {
      final theme = HydraTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, HydraColors.lightBackground);
    });

    test('dark theme enables Material 3 and deep slate scaffold color', () {
      final theme = HydraTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, HydraColors.darkBackground);
    });
  });
}
