import 'dart:math' as math;

import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Weekly bar chart comparing the past 7 days of water intake against the daily goal.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.series,
    required this.goalMl,
  });

  final List<DailySummary> series;
  final int goalMl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxIntake = series.fold<int>(
      goalMl,
      (maxVal, day) => math.max(maxVal, day.totalMl),
    );
    final ceilingMl = math.max(500, (maxIntake * 1.15).round());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('Last 7 days vs goal', style: HydraTypography.sectionTitle),
                const Spacer(),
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
                    'Goal ${HydraCalculator.formatMl(goalMl)}',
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
              height: 170,
              child: CustomPaint(
                painter: _WeeklyGoalLinePainter(
                  goalRatio: goalMl / ceilingMl,
                  lineColor: colorScheme.primary.withValues(alpha: 0.65),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in series)
                      Expanded(
                        child: _WeeklyBarColumn(
                          day: day,
                          ceilingMl: ceilingMl,
                          brightness: colorScheme.brightness,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyBarColumn extends StatelessWidget {
  const _WeeklyBarColumn({
    required this.day,
    required this.ceilingMl,
    required this.brightness,
  });

  final DailySummary day;
  final int ceilingMl;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final heightFraction =
        ceilingMl > 0 ? (day.totalMl / ceilingMl).clamp(0.0, 1.0) : 0.0;
    final barColor = HydraColors.heatmapColorForRatio(
      day.progressRatio,
      brightness: brightness,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            day.totalMl > 0
                ? HydraCalculator.formatCompactVolume(day.totalMl)
                : '0',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: colorScheme.onSurfaceVariant,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barHeight = constraints.maxHeight * heightFraction;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    width: 22,
                    height: day.totalMl > 0 ? math.max(6, barHeight) : 4,
                    decoration: BoxDecoration(
                      color: day.totalMl > 0
                          ? barColor
                          : colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            HydraDateUtils.formatShortWeekday(day.date),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyGoalLinePainter extends CustomPainter {
  _WeeklyGoalLinePainter({
    required this.goalRatio,
    required this.lineColor,
  });

  final double goalRatio;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Account for top label (~18px) and bottom weekday label (~22px).
    const topPad = 18.0;
    const bottomPad = 22.0;
    final plotHeight = size.height - topPad - bottomPad;
    if (plotHeight <= 0) return;

    final y = topPad + plotHeight * (1 - goalRatio.clamp(0.0, 1.0));
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.4;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dashWidth, size.width), y),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyGoalLinePainter oldDelegate) {
    return oldDelegate.goalRatio != goalRatio ||
        oldDelegate.lineColor != lineColor;
  }
}
