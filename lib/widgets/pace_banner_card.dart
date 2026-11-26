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
    final accent = pace.isOnTrack ? HydraColors.tierMet : HydraColors.trendDown;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                pace.isOnTrack
                    ? Icons.waves_rounded
                    : Icons.notifications_active_outlined,
                color: accent,
                size: 20,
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
                          fontWeight: FontWeight.w600,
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
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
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
