import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Thumb-friendly quick-add ml tiles, custom amount trigger, and optional undo action.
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
    final featuredIndex = presets.isEmpty ? -1 : presets.length ~/ 2;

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
              )
            else
              Text(
                'Tap to log',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 10.0;
            final columns = constraints.maxWidth >= 540
                ? 6
                : (constraints.maxWidth >= 300 ? 3 : 2);
            final tileWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var i = 0; i < presets.length; i++)
                  SizedBox(
                    width: tileWidth,
                    child: _QuickAddTile(
                      amountMl: presets[i],
                      featured: i == featuredIndex,
                      onTap: () => onQuickAdd(presets[i]),
                    ),
                  ),
                SizedBox(
                  width: tileWidth,
                  child: _CustomAddTile(onTap: onCustomAdd),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.amountMl,
    required this.featured,
    required this.onTap,
  });

  final int amountMl;
  final bool featured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    final bgColor = featured
        ? (isDark ? HydraColors.oceanBlue : HydraColors.deepOcean)
        : colorScheme.surface;
    final fgColor = featured ? Colors.white : colorScheme.onSurface;
    final iconColor = featured
        ? HydraColors.lightPrimaryFixed
        : (isDark ? HydraColors.skyWater : HydraColors.oceanBlue);
    final borderColor = featured
        ? Colors.transparent
        : (isDark
            ? Colors.white.withValues(alpha: 0.10)
            : HydraColors.lightOutlineVariant.withValues(alpha: 0.45));

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.water_drop_rounded, size: 22, color: iconColor),
                const SizedBox(height: 5),
                Text(
                  '+$amountMl ml',
                  style: HydraTypography.chipLabel.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomAddTile extends StatelessWidget {
  const _CustomAddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Material(
      color: isDark
          ? HydraColors.darkSurfaceVariant
          : HydraColors.lightSurfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : HydraColors.lightOutlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 22,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 5),
                Text(
                  'Custom',
                  style: HydraTypography.chipLabel.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
