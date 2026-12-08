import 'package:hydra/models/reminder_schedule.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet showing all computed daily reminder times.
Future<void> showReminderPreviewSheet(
  BuildContext context, {
  required ReminderPlan plan,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ReminderPreviewSheet(plan: plan),
  );
}

/// Lists the computed daily reminder slots and inactivity nudge trigger.
class ReminderPreviewSheet extends StatelessWidget {
  const ReminderPreviewSheet({
    super.key,
    required this.plan,
  });

  final ReminderPlan plan;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Scheduled reminders',
                  style: HydraTypography.sectionTitle.copyWith(fontSize: 19),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!plan.remindersEnabled || plan.dailySlots.isEmpty)
              Text(
                'Recurring daily reminders are currently turned off.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in plan.dailySlots)
                    Chip(
                      avatar: Icon(
                        Icons.notifications_none_rounded,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      label: Text(
                        HydraDateUtils.formatMinutesOfDay(slot.minutesOfDay),
                        style: HydraTypography.chipLabel,
                      ),
                    ),
                ],
              ),
            if (plan.inactivityTriggerAt != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.hourglass_bottom_rounded,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Inactivity nudge armed for ${HydraDateUtils.formatTime(plan.inactivityTriggerAt!)} (${plan.inactivityHours}h without a log)',
                        style: Theme.of(context).textTheme.bodySmall,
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
