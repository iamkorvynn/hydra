import 'package:hydra/models/water_entry.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/widgets/add_edit_entry_sheet.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:hydra/widgets/entry_list_tile.dart';
import 'package:hydra/widgets/month_calendar_card.dart';
import 'package:hydra/widgets/streak_summary_card.dart';
import 'package:material_ui/material_ui.dart';

/// Displays hydration streaks, color-coded month calendar, and selected day's logs.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
  });

  final HydraController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final today = HydraDateUtils.startOfDay(widget.controller.now);
    _displayedMonth = DateTime(today.year, today.month);
    _selectedDay = today;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  Future<void> _addForSelectedDay() async {
    final result = await showAddEditEntrySheet(
      context,
      initialDate: _selectedDay,
    );
    if (result == null) return;
    await widget.controller.addWater(
      result.amountMl,
      timestamp: result.timestamp,
      note: result.note,
    );
  }

  Future<void> _editEntry(WaterEntry entry) async {
    final result = await showAddEditEntrySheet(context, existing: entry);
    if (result == null) return;
    await widget.controller.updateEntry(
      entry.copyWith(
        amountMl: result.amountMl,
        timestamp: result.timestamp,
        note: result.note,
        clearNote: result.note == null,
      ),
    );
  }

  Future<void> _deleteEntry(WaterEntry entry) async {
    await widget.controller.deleteEntry(entry);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted ${entry.amountMl} ml'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.controller.undoLastAction();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final today = HydraDateUtils.startOfDay(controller.now);
    final selectedSummary = controller.summaryForDay(_selectedDay);
    final selectedEntries = controller.entriesForDay(_selectedDay);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreakSummaryCard(
            stats: controller.streakStats,
            streakAtRisk: controller.streakAtRisk,
          ),
          const SizedBox(height: 16),
          MonthCalendarCard(
            displayedMonth: _displayedMonth,
            selectedDay: _selectedDay,
            today: today,
            summaryLookup: controller.summaryForDay,
            onSelectDay: (day) {
              setState(() {
                _selectedDay = HydraDateUtils.startOfDay(day);
                _displayedMonth = DateTime(day.year, day.month);
              });
            },
            onPreviousMonth: () => _shiftMonth(-1),
            onNextMonth: () => _shiftMonth(1),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              HydraDateUtils.relativeDayLabel(
                                _selectedDay,
                                controller.now,
                              ),
                              style: HydraTypography.sectionTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${HydraCalculator.formatMl(selectedSummary.totalMl)} / ${HydraCalculator.formatMl(selectedSummary.goalMl)} • ${HydraCalculator.statusText(selectedSummary)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: selectedSummary.isGoalMet
                                        ? HydraColors.tierMet
                                        : colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _addForSelectedDay,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  if (!HydraDateUtils.isSameDay(_selectedDay, today)) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedDay = today;
                            _displayedMonth = DateTime(today.year, today.month);
                          });
                        },
                        icon: const Icon(Icons.today_rounded, size: 16),
                        label: const Text('Jump to today'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: selectedSummary.clampedProgress,
                      minHeight: 7,
                      color: selectedSummary.isGoalMet
                          ? HydraColors.tierMet
                          : colorScheme.primary,
                      backgroundColor: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (selectedEntries.isEmpty)
            EmptyStateView(
              icon: Icons.event_note_outlined,
              title: 'No logs for this day',
              subtitle: 'Add an intake entry for ${HydraDateUtils.formatMonthDay(_selectedDay)} if needed.',
              actionLabel: 'Log water',
              onAction: _addForSelectedDay,
            )
          else
            Column(
              children: [
                for (final entry in selectedEntries) ...[
                  EntryListTile(
                    entry: entry,
                    onEdit: () => _editEntry(entry),
                    onDelete: () => _deleteEntry(entry),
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
