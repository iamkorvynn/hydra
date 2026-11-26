import 'package:material_ui/material_ui.dart';

/// Typography styles tailored for numeric hydration metrics and readable labels.
abstract final class HydraTypography {
  /// Large hero display for ml consumed inside the water ring.
  static const TextStyle ringValue = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Subtitle under the ring value (e.g. "/ 2000 ml").
  static const TextStyle ringGoal = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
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
