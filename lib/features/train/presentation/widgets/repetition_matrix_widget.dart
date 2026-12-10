import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import 'set_widget.dart';
import '../train_strings.dart';

class RepetitionMatrixWidget extends StatelessWidget {
  final List<SetEntity> sets;
  final Set<String> selectedSetIds;
  final Set<String> selectedRepIds;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onAddSet;
  final VoidCallback? onLoadTemplate;
  final Function(String) onToggleSetSelection;
  final Function(String) onToggleRepSelection;
  final VoidCallback onSelectAll;
  final VoidCallback onDeselectAll;
  final VoidCallback onDeleteSelected;
  final VoidCallback onCopySelected;
  final Function(String setId) onAddRepToSet;
  final Function(Repetition) onEditRepetition;
  final Function(String) onDeleteRepetition;
  final Function(String setId) onDuplicateSet;
  final Function(String setId) onDeleteSet;
  final Function(String setId, String? name) onUpdateSetName;
  final Function(int oldIndex, int newIndex) onReorderSets;

  const RepetitionMatrixWidget({
    super.key,
    required this.sets,
    required this.selectedSetIds,
    required this.selectedRepIds,
    required this.targetPowerMode,
    required this.onAddSet,
    this.onLoadTemplate,
    required this.onToggleSetSelection,
    required this.onToggleRepSelection,
    required this.onSelectAll,
    required this.onDeselectAll,
    required this.onDeleteSelected,
    required this.onCopySelected,
    required this.onAddRepToSet,
    required this.onEditRepetition,
    required this.onDeleteRepetition,
    required this.onDuplicateSet,
    required this.onDeleteSet,
    required this.onUpdateSetName,
    required this.onReorderSets,
  });

  int get _workRepCount => sets.fold(0, (sum, set) => sum + set.workRepCount);

  int get _restCount => sets.fold(0, (sum, set) => sum + set.restCount);

  bool get _hasSelection {
    return selectedSetIds.isNotEmpty || selectedRepIds.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: AppOpacity.x30),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
        ),
      ),
      child: Column(
        children: [
          // Action buttons row (select all, deselect all, delete, copy)
          if (sets.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              child: Column(
                children: [
                  // First row: Select All and Deselect All
                  Row(
                    children: [
                      // Select All button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onSelectAll,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                            ),
                          ),
                          child: Text(
                            TrainStrings.selectAll,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),

                      // Deselect All button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _hasSelection ? onDeselectAll : null,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                            ),
                          ),
                          child: Text(
                            TrainStrings.deselectAll,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _hasSelection
                                  ? colorScheme.primary
                                  : colorScheme.primary.withValues(alpha: AppOpacity.x30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Second row: Delete and Copy (only show when items selected)
                  if (_hasSelection) ...[
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.sm)),
                    Row(
                      children: [
                        // Delete button
                        Expanded(
                          child: FilledButton(
                            onPressed: onDeleteSelected,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                              ),
                              backgroundColor: colorScheme.error,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                ),
                                AppSizedBox.widthXs,
                                Text(
                                  TrainStrings.delete,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.sm)),

                        // Copy button
                        Expanded(
                          child: FilledButton(
                            onPressed: onCopySelected,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                              ),
                              backgroundColor: colorScheme.primary,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.content_copy,
                                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                ),
                                AppSizedBox.widthXs,
                                Text(
                                  TrainStrings.copy,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

          // Summary (sets count, reps count, total duration)
          if (sets.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(
                left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    TrainStrings.setsRepsRests(
                        sets.length, _workRepCount, _restCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),

          // Reorderable list of sets
          if (sets.isNotEmpty)
            ReorderableListWrapper<SetEntity>(
              items: sets,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, set, index) {
                final isSetSelected = selectedSetIds.contains(set.id);
                return SetWidget(
                  key: ValueKey(set.id),
                  set: set,
                  setIndex: index,
                  isSetSelected: isSetSelected,
                  selectedRepIds: selectedRepIds,
                  targetPowerMode: targetPowerMode,
                  onToggleSetSelection: onToggleSetSelection,
                  onToggleRepSelection: onToggleRepSelection,
                  onAddRepetition: () => onAddRepToSet(set.id),
                  onEditRepetition: onEditRepetition,
                  onDeleteRepetition: onDeleteRepetition,
                  onDuplicateSet: () => onDuplicateSet(set.id),
                  onDeleteSet: () => onDeleteSet(set.id),
                  onUpdateSetName: (name) => onUpdateSetName(set.id, name),
                );
              },
              onReorder: onReorderSets,
            ),

          // Add Set button row
          Padding(
            padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Row(
              children: [
                // Add Set button
                Expanded(
                  child: _buildAddSetButton(context, colorScheme),
                ),

                // Template button (if callback provided)
                if (onLoadTemplate != null) ...[
                  SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm)),
                  _buildTemplateButton(context, colorScheme),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddSetButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: onAddSet,
      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      child: Container(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
            style: BorderStyle.solid,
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
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              TrainStrings.addSet,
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

  Widget _buildTemplateButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: onLoadTemplate,
      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      child: Container(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: AppOpacity.x30),
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
            style: BorderStyle.solid,
          ),
        ),
        child: Icon(
          Icons.list_alt_rounded,
          color: colorScheme.primary,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        ),
      ),
    );
  }
}
