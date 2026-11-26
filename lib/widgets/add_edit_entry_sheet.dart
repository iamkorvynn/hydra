import 'package:hydra/models/water_entry.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/validation.dart';
import 'package:material_ui/material_ui.dart';

/// Result returned from [AddEditEntrySheet] upon valid submission.
class EntryFormResult {
  const EntryFormResult({
    required this.amountMl,
    required this.timestamp,
    this.note,
  });

  final int amountMl;
  final DateTime timestamp;
  final String? note;
}

/// Opens a modal bottom sheet to add a custom amount or edit an existing entry.
Future<EntryFormResult?> showAddEditEntrySheet(
  BuildContext context, {
  WaterEntry? existing,
  DateTime? initialDate,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet<EntryFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => AddEditEntrySheet(
      existing: existing,
      initialDate: initialDate,
      onDelete: onDelete,
    ),
  );
}

/// Form sheet using `SingleChildScrollView + Column` so all fields validate cleanly.
class AddEditEntrySheet extends StatefulWidget {
  const AddEditEntrySheet({
    super.key,
    this.existing,
    this.initialDate,
    this.onDelete,
  });

  final WaterEntry? existing;
  final DateTime? initialDate;
  final VoidCallback? onDelete;

  @override
  State<AddEditEntrySheet> createState() => _AddEditEntrySheetState();
}

class _AddEditEntrySheetState extends State<AddEditEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late DateTime _selectedDateTime;

  static const List<int> _suggestedAmounts = [150, 250, 350, 500, 750, 1000];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing != null ? existing.amountMl.toString() : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    if (existing != null) {
      _selectedDateTime = existing.timestamp;
    } else if (widget.initialDate != null) {
      final now = DateTime.now();
      final d = widget.initialDate!;
      _selectedDateTime = DateTime(d.year, d.month, d.day, now.hour, now.minute);
    } else {
      _selectedDateTime = DateTime.now();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = int.parse(_amountController.text.trim());
    final note = _noteController.text.trim();
    Navigator.of(context).pop(
      EntryFormResult(
        amountMl: amount,
        timestamp: _selectedDateTime,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    isEditing ? 'Edit water entry' : 'Add custom water',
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                autofocus: !isEditing,
                decoration: const InputDecoration(
                  labelText: 'Amount (ml)',
                  hintText: 'e.g. 300',
                  suffixText: 'ml',
                  prefixIcon: Icon(Icons.water_drop_outlined),
                ),
                validator: HydraValidation.validateAmountMl,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in _suggestedAmounts)
                    ActionChip(
                      label: Text('$preset ml'),
                      onPressed: () {
                        _amountController.text = preset.toString();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(HydraDateUtils.formatMonthDay(_selectedDateTime)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Text(HydraDateUtils.formatTime(_selectedDateTime)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLength: HydraValidation.maxNoteLength,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. Morning glass, post-run',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: HydraValidation.validateNote,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submit,
                child: Text(isEditing ? 'Save changes' : 'Log water'),
              ),
              if (isEditing && widget.onDelete != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDelete!();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete entry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
