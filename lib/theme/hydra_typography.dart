import 'package:material_ui/material_ui.dart';

/// Typography styles tailored for numeric hydration metrics and readable labels.
abstract final class HydraTypography {
  /// Hero percentage display inside the circular progress ring.
  static const TextStyle ringPercent = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.2,
    height: 1.05,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Large hero display for ml consumed inside the water ring.
  static const TextStyle ringValue = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Subtitle under the ring value (e.g. "of 2,000 ml").
  static const TextStyle ringGoal = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Top-of-screen page title (e.g. "Hydration History", "Settings").
  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    height: 1.15,
  );

  /// Subtle subtitle directly beneath [pageTitle].
  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  /// Uppercase grouped section header used in Settings.
  static const TextStyle sectionHeaderCaps = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.9,
  );

  /// Numeric stat card headline.
  static const TextStyle statValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Section title across Dashboard, History, Patterns, and Settings.
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  /// Compact badge / chip label.
  static const TextStyle chipLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
