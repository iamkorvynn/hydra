import 'package:flutter/services.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/utils/reminder_calculator.dart';
import 'package:hydra/utils/validation.dart';
import 'package:hydra/widgets/quick_add_presets_dialog.dart';
import 'package:hydra/widgets/reminder_preview_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen for daily goal, weight suggestion, reminders, theme, and data export/clear.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final HydraController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _goalFormKey = GlobalKey<FormState>();
  late final TextEditingController _goalController;
  late final TextEditingController _weightController;

  static const List<int> _goalPresets = [1500, 2000, 2500, 3000];
  static const List<int> _intervalOptions = [30, 60, 90, 120, 180, 240];
  static const List<int> _inactivityHourOptions = [1, 2, 3, 4, 5, 6];

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _goalController = TextEditingController(
      text: settings.dailyGoalMl.toString(),
    );
    _weightController = TextEditingController(
      text: settings.bodyWeightKg != null
          ? settings.bodyWeightKg!.toStringAsFixed(
              settings.bodyWeightKg! % 1 == 0 ? 0 : 1,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _goalController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  int? get _suggestedGoalMl {
    final weight = double.tryParse(_weightController.text.trim());
    if (weight == null ||
        weight < HydraValidation.minBodyWeightKg ||
        weight > HydraValidation.maxBodyWeightKg) {
      return null;
    }
    return HydraCalculator.recommendedGoalFromWeight(weight);
  }

  Future<void> _saveGoalAndWeight() async {
    if (!(_goalFormKey.currentState?.validate() ?? false)) return;
    final goal = int.parse(_goalController.text.trim());
    final weightRaw = _weightController.text.trim();
    final weight = weightRaw.isEmpty ? null : double.parse(weightRaw);

    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(
        dailyGoalMl: goal,
        bodyWeightKg: weight,
        clearBodyWeight: weight == null,
      ),
    );
    _showMessage('Goal settings saved');
  }

  Future<void> _applySuggestedGoal() async {
    final suggested = _suggestedGoalMl;
    if (suggested == null) return;
    _goalController.text = suggested.toString();
    await _saveGoalAndWeight();
  }

  Future<void> _pickReminderTime({required bool isStart}) async {
    final settings = widget.controller.settings;
    final currentMinutes =
        isStart ? settings.reminderStartMinutes : settings.reminderEndMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMinutes ~/ 60,
        minute: currentMinutes % 60,
      ),
    );
    if (picked == null) return;
    final newMinutes = picked.hour * 60 + picked.minute;
    final start = isStart ? newMinutes : settings.reminderStartMinutes;
    final end = isStart ? settings.reminderEndMinutes : newMinutes;

    if (!HydraValidation.isValidReminderWindow(start, end)) {
      _showMessage('End time must be after start time');
      return;
    }

    await widget.controller.updateSettings(
      settings.copyWith(
        reminderStartMinutes: start,
        reminderEndMinutes: end,
      ),
    );
  }

  Future<void> _toggleReminders(bool enabled) async {
    if (enabled) {
      await widget.controller.requestNotificationPermissions();
    }
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(remindersEnabled: enabled),
    );
  }

  Future<void> _showExportDialog({required bool asJson}) async {
    final content =
        asJson ? widget.controller.exportJson() : widget.controller.exportCsv();
    final title = asJson ? 'Export JSON' : 'Export CSV';
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: content));
              if (context.mounted) {
                Navigator.of(context).pop();
                _showMessage('$title copied to clipboard');
              }
            },
            child: const Text('Copy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _editQuickAddPresets() async {
    final updated = await showQuickAddPresetsDialog(
      context,
      currentPresets: widget.controller.settings.quickAddPresets,
    );
    if (updated == null) return;
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(quickAddPresets: updated),
    );
    _showMessage('Quick-add presets updated');
  }

  Future<void> _showImportDialog() async {
    final textController = TextEditingController();
    final imported = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import JSON backup'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Paste exported Hydra JSON below to restore entries.',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: textController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: '{"app": "Hydra", "entries": [...]}',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final count = await widget.controller.importJsonBackup(
                  textController.text,
                );
                if (context.mounted) {
                  Navigator.of(context).pop(count);
                }
              } on FormatException {
                if (context.mounted) {
                  _showMessage('Invalid Hydra JSON format');
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (imported != null) {
      _showMessage('Imported $imported entr${imported == 1 ? 'y' : 'ies'}');
    }
  }

  Future<void> _confirmClearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This permanently deletes all logged water entries and resets your settings to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.controller.clearAllData();
    _goalController.text = HydraSettings.defaultDailyGoalMl.toString();
    _weightController.clear();
    _showMessage('All Hydra data cleared');
  }

  void _showMessage(String text) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final plan = ReminderCalculator.computePlan(settings: settings);
    final suggested = _suggestedGoalMl;

    // Uses SingleChildScrollView + Column (never ListView) so all form fields validate cleanly.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _goalFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Daily goal', style: HydraTypography.sectionTitle),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _goalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Daily goal (ml)',
                        suffixText: 'ml',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      validator: HydraValidation.validateDailyGoalMl,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in _goalPresets)
                          ActionChip(
                            label: Text('$preset ml'),
                            onPressed: () {
                              _goalController.text = preset.toString();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Body weight (optional, kg)',
                        hintText: 'Used for 35 ml/kg suggestion',
                        suffixText: 'kg',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                      ),
                      validator: (v) =>
                          HydraValidation.validateBodyWeightKg(v),
                    ),
                    if (suggested != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Suggested: ${HydraCalculator.formatMl(suggested)} (35 ml/kg)',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          TextButton(
                            onPressed: _applySuggestedGoal,
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _saveGoalAndWeight,
                      child: const Text('Save goal'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _editQuickAddPresets,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: Text(
                        'Quick-add presets (${settings.quickAddPresets.join(" / ")} ml)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Hydration reminders', style: HydraTypography.sectionTitle),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Recurring reminders'),
                    subtitle: Text(
                      settings.remindersEnabled
                          ? '${plan.dailySlots.length} daily nudges scheduled'
                          : 'Reminders paused',
                    ),
                    value: settings.remindersEnabled,
                    onChanged: _toggleReminders,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: _intervalOptions.contains(
                      settings.reminderIntervalMinutes,
                    )
                        ? settings.reminderIntervalMinutes
                        : 120,
                    decoration: const InputDecoration(
                      labelText: 'Reminder interval',
                      prefixIcon: Icon(Icons.timer_outlined),
                    ),
                    items: [
                      for (final mins in _intervalOptions)
                        DropdownMenuItem(
                          value: mins,
                          child: Text(_formatInterval(mins)),
                        ),
                    ],
                    onChanged: settings.remindersEnabled
                        ? (value) {
                            if (value == null) return;
                            widget.controller.updateSettings(
                              settings.copyWith(reminderIntervalMinutes: value),
                            );
                          }
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: settings.remindersEnabled
                              ? () => _pickReminderTime(isStart: true)
                              : null,
                          icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Text(
                            'From ${HydraDateUtils.formatMinutesOfDay(settings.reminderStartMinutes)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: settings.remindersEnabled
                              ? () => _pickReminderTime(isStart: false)
                              : null,
                          icon: const Icon(Icons.nightlight_outlined, size: 18),
                          label: Text(
                            'To ${HydraDateUtils.formatMinutesOfDay(settings.reminderEndMinutes)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => showReminderPreviewSheet(
                        context,
                        plan: plan,
                      ),
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: const Text('Preview reminder times'),
                    ),
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Inactivity nudge'),
                    subtitle: Text(
                      "Remind me if I haven't logged in ${settings.inactivityHours}h",
                    ),
                    value: settings.inactivityReminderEnabled,
                    onChanged: (value) async {
                      if (value) {
                        await widget.controller.requestNotificationPermissions();
                      }
                      await widget.controller.updateSettings(
                        settings.copyWith(inactivityReminderEnabled: value),
                      );
                    },
                  ),
                  if (settings.inactivityReminderEnabled) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _inactivityHourOptions.contains(
                        settings.inactivityHours,
                      )
                          ? settings.inactivityHours
                          : 3,
                      decoration: const InputDecoration(
                        labelText: 'Inactivity window',
                        prefixIcon: Icon(Icons.hourglass_bottom_rounded),
                      ),
                      items: [
                        for (final hrs in _inactivityHourOptions)
                          DropdownMenuItem(
                            value: hrs,
                            child: Text('$hrs hour${hrs == 1 ? '' : 's'}'),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        widget.controller.updateSettings(
                          settings.copyWith(inactivityHours: value),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Appearance', style: HydraTypography.sectionTitle),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) {
                      widget.controller.updateSettings(
                        settings.copyWith(themeMode: selection.first),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Data', style: HydraTypography.sectionTitle),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showExportDialog(asJson: true),
                          icon: const Icon(Icons.data_object_rounded, size: 18),
                          label: const Text('Export JSON'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showExportDialog(asJson: false),
                          icon: const Icon(Icons.table_chart_outlined, size: 18),
                          label: const Text('Export CSV'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _showImportDialog,
                    icon: const Icon(Icons.file_upload_outlined, size: 18),
                    label: const Text('Import JSON backup'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _confirmClearAllData,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_forever_outlined, size: 18),
                    label: const Text('Clear all data'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatInterval(int minutes) {
    if (minutes < 60) return 'Every $minutes min';
    if (minutes == 60) return 'Every 1 hour';
    if (minutes == 90) return 'Every 1.5 hours';
    return 'Every ${minutes ~/ 60} hours';
  }
}
