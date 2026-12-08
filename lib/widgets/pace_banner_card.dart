import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/utils/hydration_insights.dart';
import 'package:material_ui/material_ui.dart';

/// Compact Dashboard banner showing daily hydration pace and next reminder.
class PaceBannerCard extends StatelessWidget {
  const PaceBannerCard({
    super.key,
    required this.pace,
    this.nextReminderAt,
    this.milestoneLabel,
  });

  final HydrationPace pace;
  final DateTime? nextReminderAt;
  final String? milestoneLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final accent = pace.isOnTrack
        ? (isDark ? HydraColors.aquaTeal : HydraColors.oceanBlue)
        : HydraColors.trendDown;
    final badgeBg = pace.isOnTrack
        ? (isDark
            ? HydraColors.oceanBlue.withValues(alpha: 0.22)
            : HydraColors.lightSecondaryContainer)
        : HydraColors.trendDown.withValues(alpha: 0.14);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                pace.isOnTrack
                    ? Icons.waves_rounded
                    : Icons.notifications_active_outlined,
                color: pace.isOnTrack
                    ? (isDark
                        ? HydraColors.skyWater
                        : HydraColors.lightOnSecondaryContainer)
                    : accent,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestoneLabel ?? pace.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pace.expectedByNowMl > 0
                        ? 'Target by now: ${HydraCalculator.formatMl(pace.expectedByNowMl)}'
                        : 'Waking window starts soon',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    nextReminderAt != null
                        ? Icons.alarm_rounded
                        : Icons.alarm_off_rounded,
                    size: 14,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    nextReminderAt != null
                        ? HydraDateUtils.formatTime(nextReminderAt!)
                        : 'Off',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
