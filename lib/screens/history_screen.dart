import 'package:hydra/models/daily_summary.dart';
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
  final Set<String> _expandedDays = <String>{};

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
    final selectedKey = HydraDateUtils.dayKey(_selectedDay);

    final otherDayKeys = <String>[];
    final seenKeys = <String>{selectedKey};
    for (final entry in controller.allEntries) {
      final key = HydraDateUtils.dayKey(entry.timestamp);
      if (seenKeys.add(key)) {
        otherDayKeys.add(key);
        if (otherDayKeys.length >= 14) break;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Hydration History', style: HydraTypography.pageTitle),
          const SizedBox(height: 3),
          Text(
            'Daily intake & drink logs',
            style: HydraTypography.pageSubtitle.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          StreakSummaryCard(
            stats: controller.streakStats,
            streakAtRisk: controller.streakAtRisk,
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 14),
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
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    HydraDateUtils.relativeDayLabel(
                                      _selectedDay,
                                      controller.now,
                                    ),
                                    style: HydraTypography.sectionTitle,
                                  ),
                                ),
                                if (selectedSummary.isGoalMet) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: HydraColors.tierMet,
                                  ),
                                ],
                              ],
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
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: selectedSummary.clampedProgress,
                      minHeight: 9,
                      color: selectedSummary.isGoalMet
                          ? HydraColors.tierMet
                          : colorScheme.secondary,
                      backgroundColor: colorScheme.surfaceContainerHigh,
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
              subtitle:
                  'Add an intake entry for ${HydraDateUtils.formatMonthDay(_selectedDay)} if needed.',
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
          if (otherDayKeys.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Recent daily logs',
              style: HydraTypography.sectionTitle,
            ),
            const SizedBox(height: 10),
            for (final key in otherDayKeys) ...[
              _ExpandableDayCard(
                day: HydraDateUtils.parseDayKey(key),
                summary: controller.summaryForDay(
                  HydraDateUtils.parseDayKey(key),
                ),
                entries: controller.entriesForDay(
                  HydraDateUtils.parseDayKey(key),
                ),
                expanded: _expandedDays.contains(key),
                onToggle: () {
                  setState(() {
                    if (!_expandedDays.remove(key)) {
                      _expandedDays.add(key);
                    }
                  });
                },
                onEditEntry: _editEntry,
                onDeleteEntry: _deleteEntry,
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _ExpandableDayCard extends StatelessWidget {
  const _ExpandableDayCard({
    required this.day,
    required this.summary,
    required this.entries,
    required this.expanded,
    required this.onToggle,
    required this.onEditEntry,
    required this.onDeleteEntry,
  });

  final DateTime day;
  final DailySummary summary;
  final List<WaterEntry> entries;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<WaterEntry> onEditEntry;
  final ValueChanged<WaterEntry> onDeleteEntry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dateLabel =
        '${HydraDateUtils.formatShortWeekday(day)}, ${HydraDateUtils.formatMonthDay(day)}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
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
                            Row(
                              children: [
                                Text(
                                  dateLabel,
                                  style: HydraTypography.sectionTitle
                                      .copyWith(fontSize: 16),
                                ),
                                if (summary.isGoalMet) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: HydraColors.oceanBlue,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${HydraCalculator.formatMl(summary.totalMl).replaceAll(' ml', '')} / ${HydraCalculator.formatMl(summary.goalMl)}',
                        style: HydraTypography.chipLabel.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 9,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: summary.clampedProgress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: summary.isGoalMet
                              ? HydraColors.tierMet
                              : colorScheme.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1),
            Container(
              color: colorScheme.surfaceContainerLow.withValues(alpha: 0.4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    _CompactDrinkRow(
                      entry: entries[i],
                      onEdit: () => onEditEntry(entries[i]),
                      onDelete: () => onDeleteEntry(entries[i]),
                    ),
                    if (i < entries.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompactDrinkRow extends StatelessWidget {
  const _CompactDrinkRow({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final WaterEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasNote = entry.note != null && entry.note!.trim().isNotEmpty;
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 18,
              color: colorScheme.secondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${HydraDateUtils.formatTime(entry.timestamp)} — ${hasNote ? entry.note! : 'Water'}',
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              HydraCalculator.formatMl(entry.amountMl),
              style: HydraTypography.chipLabel.copyWith(
                color: colorScheme.primary,
              ),
            ),
            IconButton(
              tooltip: 'Delete entry',
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
              icon: Icon(
                Icons.close_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
