import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Displays period totals, daily averages, and up/down/steady hydration trend.
class TrendBadgeCard extends StatelessWidget {
  const TrendBadgeCard({
    super.key,
    required this.title,
    required this.stats,
    required this.trend,
  });

  final String title;
  final PeriodStats stats;
  final HydrationTrend trend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (icon, color, label) = _trendVisuals(colorScheme);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: HydraTypography.sectionTitle),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: color),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        HydraCalculator.formatMl(stats.totalMl),
                        style: HydraTypography.statValue.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily avg',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        HydraCalculator.formatMl(stats.averageDailyMl.round()),
                        style: HydraTypography.statValue.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Days met',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${stats.daysMet}/${stats.daysCount}',
                        style: HydraTypography.statValue.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color, String) _trendVisuals(ColorScheme scheme) {
    final roundedDelta = trend.deltaMl.round();
    switch (trend.direction) {
      case TrendDirection.up:
        return (
          Icons.trending_up_rounded,
          HydraColors.trendUp,
          '+$roundedDelta ml/d',
        );
      case TrendDirection.down:
        return (
          Icons.trending_down_rounded,
          HydraColors.trendDown,
          '$roundedDelta ml/d',
        );
      case TrendDirection.steady:
        return (
          Icons.trending_flat_rounded,
          scheme.onSurfaceVariant,
          'Steady',
        );
    }
  }
}
