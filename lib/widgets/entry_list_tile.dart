import 'package:hydra/models/water_entry.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a single logged water intake entry with edit and delete controls.
class EntryListTile extends StatelessWidget {
  const EntryListTile({
    super.key,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
    this.showDate = false,
  });

  final WaterEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final timeStr = HydraDateUtils.formatTime(entry.timestamp);
    final datePrefix =
        showDate ? '${HydraDateUtils.formatMonthDay(entry.timestamp)} • ' : '';
    final hasNote = entry.note != null && entry.note!.trim().isNotEmpty;

    return Semantics(
      label: '${entry.amountMl} milliliters at $timeStr',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? HydraColors.oceanBlue.withValues(alpha: 0.22)
                      : HydraColors.lightSurfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: isDark ? HydraColors.skyWater : HydraColors.oceanBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      HydraCalculator.formatMl(entry.amountMl),
                      style: HydraTypography.sectionTitle.copyWith(
                        fontSize: 16,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasNote
                          ? '$datePrefix$timeStr • ${entry.note}'
                          : '$datePrefix$timeStr',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit entry',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'Delete entry',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
