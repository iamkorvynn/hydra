import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// GitHub-style monthly ocean-blue heatmap card matching the Stitch Patterns design.
class MonthlyHeatmapCard extends StatefulWidget {
  const MonthlyHeatmapCard({
    super.key,
    required this.month,
    required this.goalMl,
    required this.summaryLookup,
  });

  final DateTime month;
  final int goalMl;
  final DailySummary Function(DateTime day) summaryLookup;

  @override
  State<MonthlyHeatmapCard> createState() => _MonthlyHeatmapCardState();
}

class _MonthlyHeatmapCardState extends State<MonthlyHeatmapCard> {
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static final DateFormat _monthOnlyFormat = DateFormat.MMMM();

  DateTime? _inspectedDay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final firstOfMonth = DateTime(widget.month.year, widget.month.month, 1);
    final daysInMonth = DateTime(widget.month.year, widget.month.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - DateTime.monday;
    final totalCells = leadingEmpty + daysInMonth;

    final inspectedSummary =
        _inspectedDay != null ? widget.summaryLookup(_inspectedDay!) : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _monthOnlyFormat.format(firstOfMonth),
                        style: HydraTypography.sectionTitle.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        inspectedSummary != null
                            ? '${HydraDateUtils.formatMonthDay(inspectedSummary.date)} · ${HydraCalculator.formatMl(inspectedSummary.totalMl)} (${inspectedSummary.percentage}% of goal)'
                            : 'Tap any day to inspect intake',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Goal: ${HydraCalculator.formatMl(widget.goalMl)}',
                    style: HydraTypography.chipLabel.copyWith(
                      fontSize: 12,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final label in _weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                if (index < leadingEmpty) {
                  return const SizedBox.shrink();
                }
                final dayNumber = index - leadingEmpty + 1;
                final day = DateTime(
                  widget.month.year,
                  widget.month.month,
                  dayNumber,
                );
                final summary = widget.summaryLookup(day);
                final ratio = summary.progressRatio;
                final fillColor = HydraColors.heatmapColorForRatio(
                  ratio,
                  brightness: colorScheme.brightness,
                );
                final isInspected = _inspectedDay != null &&
                    HydraDateUtils.isSameDay(_inspectedDay!, day);
                final useLightText = summary.totalMl > 0 &&
                    (isDark ? ratio >= 0.4 : ratio >= 0.7);

                return InkWell(
                  onTap: () => setState(() => _inspectedDay = day),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(10),
                      border: isInspected
                          ? Border.all(color: colorScheme.primary, width: 2)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayNumber',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: useLightText
                                ? Colors.white
                                : colorScheme.onSurfaceVariant,
                            fontWeight: isInspected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Daily goal ${HydraCalculator.formatMl(widget.goalMl)}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const Spacer(),
                Text(
                  'Less',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(width: 6),
                for (final sampleRatio in const [0.0, 0.25, 0.55, 0.85, 1.0]) ...[
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: HydraColors.heatmapColorForRatio(
                        sampleRatio,
                        brightness: colorScheme.brightness,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  'More',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
