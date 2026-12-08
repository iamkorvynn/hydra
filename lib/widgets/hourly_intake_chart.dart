import 'dart:math' as math;

import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Displays average water intake across all 24 hours of the day (`0..23`).
class HourlyIntakeChart extends StatelessWidget {
  const HourlyIntakeChart({
    super.key,
    required this.hourlyAverages,
  });

  final List<HourlyAverage> hourlyAverages;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final peak = _findPeakHour();
    final maxAvg = hourlyAverages.fold<double>(
      0,
      (best, item) => math.max(best, item.averageMl),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Average intake by hour',
                  style: HydraTypography.sectionTitle,
                ),
                const Spacer(),
                if (peak != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Peak ${_formatHour(peak.hour)} (${HydraCalculator.formatMl(peak.averageMl.round())})',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final item in hourlyAverages)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final fraction = maxAvg > 0
                                ? (item.averageMl / maxAvg).clamp(0.0, 1.0)
                                : 0.0;
                            final barHeight = constraints.maxHeight * fraction;
                            final isPeak = peak != null && item.hour == peak.hour;
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: item.averageMl > 0
                                    ? math.max(4, barHeight)
                                    : 3,
                                decoration: BoxDecoration(
                                  color: item.averageMl <= 0
                                      ? colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5)
                                      : (isPeak
                                          ? HydraColors.tierMet
                                          : colorScheme.primary
                                              .withValues(alpha: 0.78)),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('12a', style: Theme.of(context).textTheme.labelSmall),
                Text('6a', style: Theme.of(context).textTheme.labelSmall),
                Text('12p', style: Theme.of(context).textTheme.labelSmall),
                Text('6p', style: Theme.of(context).textTheme.labelSmall),
                Text('11p', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  HourlyAverage? _findPeakHour() {
    HourlyAverage? best;
    for (final item in hourlyAverages) {
      if (item.averageMl > 0 &&
          (best == null || item.averageMl > best.averageMl)) {
        best = item;
      }
    }
    return best;
  }

  String _formatHour(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }
}
