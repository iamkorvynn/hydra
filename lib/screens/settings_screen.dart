import 'package:flutter/services.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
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

  Future<void> _adjustQuickAddPreset(int index, int delta) async {
    final presets = List<int>.from(widget.controller.settings.quickAddPresets);
    if (index < 0 || index >= presets.length) return;
    final updated = (presets[index] + delta).clamp(
      HydraValidation.minAmountMl,
      HydraValidation.maxAmountMl,
    );
    if (updated == presets[index]) return;
    presets[index] = updated;
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(quickAddPresets: presets),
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
    final plan = ReminderCalculator.computePlan(
      settings: settings,
      now: widget.controller.now,
    );
    final suggested = _suggestedGoalMl;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    // Uses SingleChildScrollView + Column (never ListView) so all form fields validate cleanly.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Settings', style: HydraTypography.pageTitle),
          const SizedBox(height: 3),
          Text(
            'Preferences & hydration goals',
            style: HydraTypography.pageSubtitle.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel('HYDRATION GOAL & BODY WEIGHT'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _goalFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _SettingsIconBadge(
                          icon: Icons.flag_rounded,
                          bgColor: isDark
                              ? HydraColors.oceanBlue.withValues(alpha: 0.24)
                              : HydraColors.lightSecondaryContainer,
                          iconColor: isDark
                              ? HydraColors.skyWater
                              : HydraColors.lightOnSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Goal',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                suggested != null &&
                                        suggested == settings.dailyGoalMl
                                    ? 'Recommended target'
                                    : 'Daily hydration target',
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
                        const SizedBox(width: 8),
                        Text(
                          '${HydraCalculator.formatMl(settings.dailyGoalMl)} / day',
                          style: HydraTypography.sectionTitle.copyWith(
                            fontSize: 15.5,
                            color: colorScheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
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
                    const Divider(height: 28),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Suggested: ${HydraCalculator.formatMl(suggested)} (35 ml/kg)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            TextButton(
                              onPressed: _applySuggestedGoal,
                              child: const Text('Apply'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _saveGoalAndWeight,
                      child: const Text('Save goal'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('QUICK-ADD SIZES'),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < settings.quickAddPresets.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        _SettingsIconBadge(
                          icon: _presetIcon(i),
                          bgColor: colorScheme.surfaceContainerLow,
                          iconColor: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _presetTitle(i),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '+${settings.quickAddPresets[i]} ml',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Decrease preset ${i + 1}',
                          onPressed: () => _adjustQuickAddPreset(i, -50),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.surfaceContainer,
                            foregroundColor: colorScheme.onSurface,
                          ),
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          constraints: const BoxConstraints.tightFor(
                            width: 34,
                            height: 34,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          tooltip: 'Increase preset ${i + 1}',
                          onPressed: () => _adjustQuickAddPreset(i, 50),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.surfaceContainer,
                            foregroundColor: colorScheme.onSurface,
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          constraints: const BoxConstraints.tightFor(
                            width: 34,
                            height: 34,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                ],
                InkWell(
                  onTap: _editQuickAddPresets,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Quick-add presets (${settings.quickAddPresets.join(" / ")} ml)',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('REMINDERS'),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: _SettingsIconBadge(
                          icon: Icons.notifications_active_outlined,
                          bgColor: isDark
                              ? HydraColors.oceanBlue.withValues(alpha: 0.24)
                              : HydraColors.lightSecondaryContainer,
                          iconColor: isDark
                              ? HydraColors.skyWater
                              : HydraColors.lightOnSecondaryContainer,
                        ),
                        title: const Text(
                          'Hydration Reminders',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          settings.remindersEnabled
                              ? '${plan.dailySlots.length} daily nudges scheduled'
                              : 'Reminders paused',
                        ),
                        value: settings.remindersEnabled,
                        onChanged: _toggleReminders,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        key: ValueKey('interval_${settings.reminderIntervalMinutes}'),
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: _SettingsIconBadge(
                          icon: Icons.hourglass_bottom_rounded,
                          bgColor: colorScheme.surfaceContainerLow,
                          iconColor: colorScheme.primary,
                        ),
                        title: const Text(
                          'Inactivity nudge',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          "Remind me if I haven't logged in ${settings.inactivityHours}h",
                        ),
                        value: settings.inactivityReminderEnabled,
                        onChanged: (value) async {
                          if (value) {
                            await widget.controller
                                .requestNotificationPermissions();
                          }
                          await widget.controller.updateSettings(
                            settings.copyWith(inactivityReminderEnabled: value),
                          );
                        },
                      ),
                      if (settings.inactivityReminderEnabled) ...[
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          key: ValueKey('inactivity_${settings.inactivityHours}'),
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
                const Divider(height: 1),
                InkWell(
                  onTap: () => showReminderPreviewSheet(context, plan: plan),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Preview reminder times',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('APPEARANCE'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text('Theme', style: HydraTypography.sectionTitle),
                      const Spacer(),
                      Text(
                        'Fresh Aqua',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ThemeModeSelector(
                    selected: settings.themeMode,
                    onSelected: (mode) {
                      widget.controller.updateSettings(
                        settings.copyWith(themeMode: mode),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('DATA & STORAGE'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: colorScheme.errorContainer.withValues(
              alpha: isDark ? 0.35 : 0.55,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: colorScheme.error.withValues(alpha: 0.25),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _confirmClearAllData,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    _SettingsIconBadge(
                      icon: Icons.delete_forever_outlined,
                      bgColor: colorScheme.errorContainer,
                      iconColor: colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Clear all data',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            'Reset history, streaks, and preferences',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: colorScheme.onErrorContainer
                                      .withValues(alpha: 0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onErrorContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _presetIcon(int index) {
    const icons = [
      Icons.water_drop_outlined,
      Icons.local_drink_outlined,
      Icons.local_cafe_outlined,
      Icons.water_outlined,
      Icons.sports_bar_outlined,
    ];
    if (index < icons.length) return icons[index];
    return Icons.local_drink_outlined;
  }

  String _presetTitle(int index) {
    const names = [
      'Small Sip',
      'Small Glass',
      'Standard Cup',
      'Tall Glass',
      'Water Bottle',
    ];
    if (index < names.length) return names[index];
    return 'Preset ${index + 1}';
  }

  String _formatInterval(int minutes) {
    if (minutes < 60) return 'Every $minutes min';
    if (minutes == 60) return 'Every 1 hour';
    if (minutes == 90) return 'Every 1.5 hours';
    return 'Every ${minutes ~/ 60} hours';
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: HydraTypography.sectionHeaderCaps.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  const _SettingsIconBadge({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: iconColor),
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({
    required this.selected,
    required this.onSelected,
  });

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    const options = [
      (ThemeMode.system, 'System', Icons.brightness_auto_outlined),
      (ThemeMode.light, 'Light', Icons.light_mode_outlined),
      (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (mode, label, icon) in options)
            Expanded(
              child: _ThemeOptionButton(
                label: label,
                icon: icon,
                selected: selected == mode,
                isDark: isDark,
                onTap: () => onSelected(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pillColor = selected
        ? (isDark ? HydraColors.darkSurfaceContainerHigh : colorScheme.surface)
        : Colors.transparent;
    final fgColor = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Material(
      color: pillColor,
      elevation: selected ? 0.5 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fgColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fgColor,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
