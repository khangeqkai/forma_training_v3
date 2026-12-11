import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import 'repetition_row_widget.dart';
import '../train_strings.dart';

/// One set of the workout editor: its header, its reps and rests, and the
/// Add rep button. Work reps are numbered; rests are slim lines.
///
/// In select mode the header and rows show checkboxes and tapping ticks;
/// the per-set and per-row buttons are hidden.
class SetWidget extends StatelessWidget {
  final SetEntity set;
  final int setIndex; // 0-based index for display
  final bool isSetSelected;
  final bool selecting;
  final Set<String> selectedRepIds;
  final TargetPowerMode targetPowerMode;
  final ValueChanged<String> onToggleSetSelection;
  final ValueChanged<String> onToggleRepSelection;
  final VoidCallback onAddRepetition;
  final ValueChanged<Repetition> onEditRepetition;
  final ValueChanged<String> onDeleteRepetition;
  final VoidCallback onDuplicateSet;
  final VoidCallback onDeleteSet;

  const SetWidget({
    super.key,
    required this.set,
    required this.setIndex,
    required this.isSetSelected,
    required this.selecting,
    required this.selectedRepIds,
    required this.targetPowerMode,
    required this.onToggleSetSelection,
    required this.onToggleRepSelection,
    required this.onAddRepetition,
    required this.onEditRepetition,
    required this.onDeleteRepetition,
    required this.onDuplicateSet,
    required this.onDeleteSet,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacingSm = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final spacingMd = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    var workNumber = 0;
    final rows = [
      for (final repetition in set.repetitions)
        RepetitionRowWidget(
          key: ValueKey(repetition.id),
          index: repetition.type == RepetitionType.rest ? null : ++workNumber,
          repetition: repetition,
          isSelected: selectedRepIds.contains(repetition.id),
          selecting: selecting,
          targetPowerMode: targetPowerMode,
          onToggleSelection: () => onToggleRepSelection(repetition.id),
          onEdit: () => onEditRepetition(repetition),
          onDelete: () => onDeleteRepetition(repetition.id),
        ),
    ];

    return Container(
      margin: EdgeInsets.only(left: spacingSm, right: spacingSm, bottom: spacingMd),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: AppOpacity.x30),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(
          color: isSetSelected
              ? colorScheme.tertiary
              : colorScheme.primary.withValues(alpha: AppOpacity.x30),
          width: isSetSelected ? AppBorderWidth.thick : AppBorderWidth.hairline,
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context, colorScheme),
          ...rows,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacingMd, vertical: spacingSm),
            child: selecting ? null : _buildAddRepetitionButton(context, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    final iconSize = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);
    final header = Padding(
      padding: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      ),
      child: SizedBox(
        height: AppComponentHeights.buttonMedium,
        child: Row(
          children: [
            if (selecting) ...[
              SelectBox(selected: isSetSelected),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            ],
            Expanded(
              child: Text(
                set.getDisplayName(setIndex),
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              TrainStrings.setSummary(set.workRepCount, set.formattedTotalDuration),
              style: textTheme.bodySmall?.copyWith(color: colorScheme.primary),
            ),
            if (!selecting) ...[
              IconButton(
                tooltip: TrainStrings.duplicateSet,
                onPressed: onDuplicateSet,
                icon: Icon(Icons.content_copy, size: iconSize, color: colorScheme.primary),
              ),
              IconButton(
                tooltip: TrainStrings.deleteSet,
                onPressed: onDeleteSet,
                icon: Icon(Icons.delete_outline, size: iconSize, color: colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
    if (!selecting) return header;
    return InkWell(
      onTap: () => onToggleSetSelection(set.id),
      borderRadius: BorderRadius.circular(AppBorderRadius.md),
      child: header,
    );
  }

  Widget _buildAddRepetitionButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: onAddRepetition,
      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      child: Container(
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
            ),
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            Text(
              TrainStrings.addRepetition,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
