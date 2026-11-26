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
                final tierColor = HydraColors.colorForRatio(
                  summary.progressRatio,
                  brightness: colorScheme.brightness,
                );

                final hasIntake = summary.totalMl > 0;
                final fillColor = !inMonth
                    ? Colors.transparent
                    : (hasIntake
                        ? tierColor.withValues(alpha: 0.85)
                        : colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.45));

                final textColor = !inMonth
                    ? colorScheme.onSurfaceVariant.withValues(alpha: 0.35)
                    : (hasIntake ? Colors.white : colorScheme.onSurface);

                return InkWell(
                  onTap: () => onSelectDay(day),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(10),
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
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 10,
              runSpacing: 6,
              children: const [
                _LegendItem(color: HydraColors.tierLow, label: '<50%'),
                _LegendItem(color: HydraColors.tierMid, label: '50–79%'),
                _LegendItem(color: HydraColors.tierNear, label: '80–99%'),
                _LegendItem(color: HydraColors.tierMet, label: 'Goal met'),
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
