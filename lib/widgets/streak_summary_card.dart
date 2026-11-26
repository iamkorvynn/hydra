import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Displays current streak, longest streak ever, and total goal-met days.
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({
    super.key,
    required this.stats,
  });

  final StreakStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _StreakColumn(
                icon: Icons.local_fire_department_rounded,
                iconColor: stats.currentStreak > 0
                    ? HydraColors.streakAmber
                    : colorScheme.onSurfaceVariant,
                label: 'Current streak',
                value: _daysLabel(stats.currentStreak),
              ),
            ),
            Container(
              width: 1,
              height: 44,
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(
              child: _StreakColumn(
                icon: Icons.emoji_events_rounded,
                iconColor: HydraColors.tierMet,
                label: 'Longest ever',
                value: _daysLabel(stats.longestStreak),
              ),
            ),
            Container(
              width: 1,
              height: 44,
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(
              child: _StreakColumn(
                icon: Icons.check_circle_outline_rounded,
                iconColor: colorScheme.primary,
                label: 'Days met',
                value: '${stats.totalDaysMet}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _daysLabel(int count) => count == 1 ? '1 day' : '$count days';
}

class _StreakColumn extends StatelessWidget {
  const _StreakColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: HydraTypography.statValue.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
