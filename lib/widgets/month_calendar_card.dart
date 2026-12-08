import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Color-coded month calendar grid showing daily goal completion levels.
class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    super.key,
    required this.displayedMonth,
    required this.selectedDay,
    required this.today,
    required this.summaryLookup,
    required this.onSelectDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime displayedMonth;
  final DateTime selectedDay;
  final DateTime today;
  final DailySummary Function(DateTime day) summaryLookup;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  static const List<String> _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final days = HydraDateUtils.monthGridDays(
      displayedMonth.year,
      displayedMonth.month,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    HydraDateUtils.formatMonthYear(displayedMonth),
                    style: HydraTypography.sectionTitle,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final label in _weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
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
              itemCount: days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                final day = days[index];
                final inMonth = day.month == displayedMonth.month;
                final isSelected = HydraDateUtils.isSameDay(day, selectedDay);
                final isToday = HydraDateUtils.isSameDay(day, today);
                final summary = summaryLookup(day);
                final isDark = colorScheme.brightness == Brightness.dark;
                final heatColor = HydraColors.heatmapColorForRatio(
                  summary.progressRatio,
                  brightness: colorScheme.brightness,
                );

                final hasIntake = summary.totalMl > 0;
                final fillColor = !inMonth
                    ? Colors.transparent
                    : (hasIntake
                        ? heatColor
                        : colorScheme.surfaceContainerLow);

                final useLightText = hasIntake &&
                    (isDark
                        ? summary.progressRatio >= 0.4
                        : summary.progressRatio >= 0.7);
                final textColor = !inMonth
                    ? colorScheme.onSurfaceVariant.withValues(alpha: 0.35)
                    : (useLightText ? Colors.white : colorScheme.onSurface);

                return InkWell(
                  onTap: () => onSelectDay(day),
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : (isToday
                                ? colorScheme.secondary
                                : Colors.transparent),
                        width: isSelected ? 2.2 : (isToday ? 1.4 : 0),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: textColor,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 10,
              runSpacing: 6,
              children: [
                _LegendItem(
                  color: HydraColors.heatmapColorForRatio(
                    0.25,
                    brightness: colorScheme.brightness,
                  ),
                  label: '<50%',
                ),
                _LegendItem(
                  color: HydraColors.heatmapColorForRatio(
                    0.55,
                    brightness: colorScheme.brightness,
                  ),
                  label: '50–79%',
                ),
                _LegendItem(
                  color: HydraColors.heatmapColorForRatio(
                    0.85,
                    brightness: colorScheme.brightness,
                  ),
                  label: '80–99%',
                ),
                _LegendItem(
                  color: HydraColors.heatmapColorForRatio(
                    1.0,
                    brightness: colorScheme.brightness,
                  ),
                  label: 'Goal met',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
