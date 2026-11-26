import 'package:hydra/theme/hydra_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Quick-add ml buttons, custom amount trigger, and optional undo pill.
class QuickAddBar extends StatelessWidget {
  const QuickAddBar({
    super.key,
    required this.presets,
    required this.onQuickAdd,
    required this.onCustomAdd,
    this.canUndo = false,
    this.undoLabel,
    this.onUndo,
  });

  final List<int> presets;
  final ValueChanged<int> onQuickAdd;
  final VoidCallback onCustomAdd;
  final bool canUndo;
  final String? undoLabel;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Quick add', style: HydraTypography.sectionTitle),
            const Spacer(),
            if (canUndo && onUndo != null)
              TextButton.icon(
                onPressed: onUndo,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(undoLabel ?? 'Undo'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final ml in presets)
              FilledButton.tonalIcon(
                onPressed: () => onQuickAdd(ml),
                icon: const Icon(Icons.water_drop_rounded, size: 18),
                label: Text('+$ml ml', style: HydraTypography.chipLabel),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: onCustomAdd,
              icon: Icon(
                Icons.tune_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              label: const Text('Custom', style: HydraTypography.chipLabel),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
