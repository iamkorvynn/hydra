import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the user's highest-intake days ranked from best to fifth.
class BestDaysCard extends StatelessWidget {
  const BestDaysCard({
    super.key,
    required this.bestDays,
  });

  final List<DailySummary> bestDays;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Top hydration days', style: HydraTypography.sectionTitle),
            const SizedBox(height: 10),
            if (bestDays.isEmpty)
              Text(
                'Your highest-intake days will appear here once you start logging.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < bestDays.length; i++) ...[
                    _BestDayRow(rank: i + 1, summary: bestDays[i]),
                    if (i < bestDays.length - 1) const Divider(height: 14),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _BestDayRow extends StatelessWidget {
  const _BestDayRow({
    required this.rank,
    required this.summary,
  });

  final int rank;
  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: rank == 1
              ? HydraColors.streakAmber.withValues(alpha: 0.2)
              : colorScheme.surfaceContainerHighest,
          child: Text(
            '$rank',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: rank == 1
                      ? HydraColors.streakAmber
                      : colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            HydraDateUtils.formatMonthDay(summary.date),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        Text(
          HydraCalculator.formatMl(summary.totalMl),
          style: HydraTypography.chipLabel,
        ),
        const SizedBox(width: 8),
        Icon(
          summary.isGoalMet
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: summary.isGoalMet
              ? HydraColors.tierMet
              : colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
