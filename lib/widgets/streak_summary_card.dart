import 'package:hydra/models/streak_stats.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Displays current streak, longest streak ever, and total goal-met days.
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({
    super.key,
    required this.stats,
    this.streakAtRisk = false,
  });

  final StreakStats stats;
  final bool streakAtRisk;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StreakColumn(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: stats.currentStreak > 0
                        ? HydraColors.streakAmber
                        : colorScheme.onSurfaceVariant,
                    label: 'Current streak',
                    value: HydraCalculator.formatStreakText(stats.currentStreak),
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
                    value: HydraCalculator.formatStreakText(stats.longestStreak),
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
            if (streakAtRisk) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: HydraColors.streakAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: HydraColors.streakAmber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Reach today’s goal to extend your streak',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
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
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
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
