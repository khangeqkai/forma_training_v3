import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import 'repetition_row_widget.dart';
import '../train_strings.dart';

/// One set of the workout editor: a heading row (name, summary, a menu with
/// Copy set and Delete set), its reps and rests, and the Add rep button.
/// Work reps are numbered; rests are labelled dividers. No box of its own.
///
/// In select mode the header and rows show checkboxes and tapping ticks;
/// the menu and Add rep are hidden.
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
        ),
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context, colorScheme),
          Container(
            height: AppBorderWidth.hairline,
            color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
          ),
          ...rows,
          if (!selecting)
            Padding(
              padding: EdgeInsets.only(top: spacingSm),
              child: _buildAddRepetitionButton(context, colorScheme),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    final dim = colorScheme.primary.withValues(alpha: AppOpacity.x50);
    final header = SizedBox(
      height: AppComponentHeights.buttonMedium,
      child: Row(
        children: [
          if (selecting) ...[
            SelectBox(selected: isSetSelected),
            SizedBox(
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          ],
          Expanded(
            child: Text(
              set.getDisplayName(setIndex),
              style: textTheme.titleMedium?.copyWith(
                color: isSetSelected
                    ? colorScheme.tertiary
                    : colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            TrainStrings.setSummary(
                set.workRepCount, set.formattedTotalDuration),
            style: textTheme.bodySmall?.copyWith(color: dim),
          ),
          if (!selecting) _buildMenu(context, colorScheme),
        ],
      ),
    );
    if (!selecting) return header;
    return InkWell(
      onTap: () => onToggleSetSelection(set.id),
      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      child: header,
    );
  }

  Widget _buildMenu(BuildContext context, ColorScheme colorScheme) {
    return PopupMenuButton<_SetAction>(
      tooltip: TrainStrings.setMenu,
      icon: Icon(
        Icons.more_horiz,
        color: colorScheme.primary.withValues(alpha: AppOpacity.x40),
        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
      ),
      onSelected: (action) => switch (action) {
        _SetAction.copy => onDuplicateSet(),
        _SetAction.delete => onDeleteSet(),
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _SetAction.copy,
          child: Text(TrainStrings.copySet),
        ),
        PopupMenuItem(
          value: _SetAction.delete,
          child: Text(
            TrainStrings.deleteSet,
            style: TextStyle(color: colorScheme.error),
          ),
        ),
      ],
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

enum _SetAction { copy, delete }
