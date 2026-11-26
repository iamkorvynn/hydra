import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/validation.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a dialog to customize the 5 quick-add ml button volumes.
Future<List<int>?> showQuickAddPresetsDialog(
  BuildContext context, {
  required List<int> currentPresets,
}) {
  return showDialog<List<int>>(
    context: context,
    builder: (context) => QuickAddPresetsDialog(currentPresets: currentPresets),
  );
}

/// Form dialog using `SingleChildScrollView + Column` to edit quick-add volumes.
class QuickAddPresetsDialog extends StatefulWidget {
  const QuickAddPresetsDialog({
    super.key,
    required this.currentPresets,
  });

  final List<int> currentPresets;

  @override
  State<QuickAddPresetsDialog> createState() => _QuickAddPresetsDialogState();
}

class _QuickAddPresetsDialogState extends State<QuickAddPresetsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final source = widget.currentPresets.isNotEmpty
        ? widget.currentPresets
        : HydraSettings.defaultQuickAddPresets;
    _controllers = List<TextEditingController>.generate(5, (i) {
      final value = i < source.length
          ? source[i]
          : HydraSettings.defaultQuickAddPresets[i];
      return TextEditingController(text: value.toString());
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetDefaults() {
    for (var i = 0; i < _controllers.length; i++) {
      _controllers[i].text =
          HydraSettings.defaultQuickAddPresets[i].toString();
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final values = _controllers
        .map((c) => int.parse(c.text.trim()))
        .toList(growable: false);
    Navigator.of(context).pop(values);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Quick-add amounts'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _controllers.length; i++) ...[
                  TextFormField(
                    controller: _controllers[i],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Button ${i + 1} (ml)',
                      suffixText: 'ml',
                    ),
                    validator: HydraValidation.validateAmountMl,
                  ),
                  if (i < _controllers.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _resetDefaults,
          child: const Text('Defaults'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
