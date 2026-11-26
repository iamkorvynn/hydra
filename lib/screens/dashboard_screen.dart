import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/widgets/add_edit_entry_sheet.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:hydra/widgets/entry_list_tile.dart';
import 'package:hydra/widgets/pace_banner_card.dart';
import 'package:hydra/widgets/quick_add_bar.dart';
import 'package:hydra/widgets/stat_card.dart';
import 'package:hydra/widgets/water_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// Primary screen showing today's ring, quick-add buttons, streak, weekly avg, and recent logs.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.animateWave = true,
  });

  final HydraController controller;
  final bool animateWave;

  Future<void> _quickAdd(BuildContext context, int amountMl) async {
    await controller.addWater(amountMl);
    if (!context.mounted) return;
    _showUndoSnackBar(context, 'Added $amountMl ml');
  }

  Future<void> _openCustomAdd(BuildContext context) async {
    final result = await showAddEditEntrySheet(
      context,
      initialDate: controller.now,
    );
    if (result == null) return;
    await controller.addWater(
      result.amountMl,
      timestamp: result.timestamp,
      note: result.note,
    );
    if (!context.mounted) return;
    _showUndoSnackBar(context, 'Logged ${result.amountMl} ml');
  }

  Future<void> _editEntry(BuildContext context, WaterEntry entry) async {
    final result = await showAddEditEntrySheet(
      context,
      existing: entry,
      onDelete: () => _deleteEntry(context, entry),
    );
    if (result == null) return;
    await controller.updateEntry(
      entry.copyWith(
        amountMl: result.amountMl,
        timestamp: result.timestamp,
        note: result.note,
        clearNote: result.note == null,
      ),
    );
    if (!context.mounted) return;
    _showUndoSnackBar(context, 'Updated entry to ${result.amountMl} ml');
  }

  Future<void> _deleteEntry(BuildContext context, WaterEntry entry) async {
    await controller.deleteEntry(entry);
    if (!context.mounted) return;
    _showUndoSnackBar(context, 'Deleted ${entry.amountMl} ml');
  }

  void _showUndoSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            controller.undoLastAction();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = controller.todaySummary;
    final streak = controller.streakStats;
    final weeklyAvg = controller.patterns.sevenDay.averageDailyMl.round();
    final recent = controller.recentEntries;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  WaterProgressRing(
                    summary: summary,
                    animateWave: animateWave,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    summary.remainingMl > 0
                        ? '${summary.entryCount} log${summary.entryCount == 1 ? '' : 's'} today • ~${HydraCalculator.remainingGlasses(summary)} glass${HydraCalculator.remainingGlasses(summary) == 1 ? '' : 'es'} (250 ml) left'
                        : '${summary.entryCount} log${summary.entryCount == 1 ? '' : 's'} today • Goal ${HydraCalculator.formatMl(summary.goalMl)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          PaceBannerCard(
            pace: controller.todayPace,
            nextReminderAt: controller.nextReminderAt,
            milestoneLabel: controller.streakMilestone,
          ),
          const SizedBox(height: 18),
          QuickAddBar(
            presets: controller.settings.quickAddPresets,
            onQuickAdd: (ml) => _quickAdd(context, ml),
            onCustomAdd: () => _openCustomAdd(context),
            canUndo: controller.canUndo,
            undoLabel: controller.lastUndo != null ? 'Undo last' : null,
            onUndo: () => controller.undoLastAction(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  accentColor: streak.currentStreak > 0
                      ? HydraColors.streakAmber
                      : null,
                  label: 'Current streak',
                  value:
                      '${streak.currentStreak} day${streak.currentStreak == 1 ? '' : 's'}',
                  subtitle: 'Best: ${streak.longestStreak}d',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.water_rounded,
                  label: '7-day average',
                  value: HydraCalculator.formatMl(weeklyAvg),
                  subtitle:
                      '${controller.patterns.sevenDay.daysMet}/7 days met',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text('Recent entries', style: HydraTypography.sectionTitle),
              const Spacer(),
              if (recent.isNotEmpty)
                Text(
                  '${controller.allEntries.length} total',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (recent.isEmpty)
            EmptyStateView(
              icon: Icons.water_drop_outlined,
              title: 'No water logged yet',
              subtitle:
                  'Tap any quick-add button above or enter a custom amount to start tracking.',
              actionLabel: 'Add custom amount',
              onAction: () => _openCustomAdd(context),
            )
          else
            Column(
              children: [
                for (final entry in recent) ...[
                  EntryListTile(
                    entry: entry,
                    showDate: !HydraDateUtils.isSameDay(
                      entry.timestamp,
                      controller.now,
                    ),
                    onEdit: () => _editEntry(context, entry),
                    onDelete: () => _deleteEntry(context, entry),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
