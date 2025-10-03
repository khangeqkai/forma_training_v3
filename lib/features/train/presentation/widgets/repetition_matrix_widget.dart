import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import 'repetition_row_widget.dart';

class RepetitionMatrixWidget extends StatelessWidget {
  final List<Repetition> repetitions;
  final Set<String> selectedIds;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onAddRepetition;
  final VoidCallback? onLoadTemplate; // New callback for template loading
  final Function(String) onToggleSelection;
  final VoidCallback onSelectAll;
  final VoidCallback onDeselectAll;
  final VoidCallback onDeleteSelected;
  final VoidCallback onCopySelected;
  final Function(Repetition) onEditRepetition;
  final Function(String) onDeleteRepetition;

  const RepetitionMatrixWidget({
    super.key,
    required this.repetitions,
    required this.selectedIds,
    required this.targetPowerMode,
    required this.onAddRepetition,
    this.onLoadTemplate,
    required this.onToggleSelection,
    required this.onSelectAll,
    required this.onDeselectAll,
    required this.onDeleteSelected,
    required this.onCopySelected,
    required this.onEditRepetition,
    required this.onDeleteRepetition,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // Action buttons row (select all, deselect all, delete, copy)
          if (repetitions.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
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
                              color: colorScheme.primary.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'Select All',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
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
                          onPressed: selectedIds.isNotEmpty
                              ? onDeselectAll
                              : null,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'Deselect All',
                            style: TextStyle(
                              color: selectedIds.isNotEmpty
                                  ? colorScheme.primary
                                  : colorScheme.primary.withValues(alpha: 0.3),
                              fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Second row: Delete and Copy (only show when items selected)
                  if (selectedIds.isNotEmpty) ...[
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
                                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Delete ${selectedIds.length}',
                                  style: TextStyle(
                                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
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
                                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Copy ${selectedIds.length}',
                                  style: TextStyle(
                                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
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

          // Repetition count and total duration summary
          if (repetitions.isNotEmpty)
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
                    '${repetitions.length} reps • ${RepetitionFormatService.formatTotalDuration(RepetitionFormatService.calculateTotalDuration(repetitions))}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),

          // List of repetitions
          if (repetitions.isNotEmpty)
            ...repetitions.asMap().entries.map((entry) {
              final index = entry.key;
              final repetition = entry.value;
              final isSelected = selectedIds.contains(repetition.id);
              return RepetitionRowWidget(
                key: ValueKey(repetition.id),
                index: index + 1, // 1-based index for display
                repetition: repetition,
                isSelected: isSelected,
                targetPowerMode: targetPowerMode,
                onToggleSelection: () => onToggleSelection(repetition.id),
                onEdit: () => onEditRepetition(repetition),
                onDelete: () => onDeleteRepetition(repetition.id),
              );
            }),

          // Add button row
          Padding(
            padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            child: Row(
              children: [
                // Add Repetition button
                Expanded(
                  child: _buildAddRepetitionButton(context, colorScheme),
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

  Widget _buildAddRepetitionButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: onAddRepetition,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            SizedBox(
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Add Repetition',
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Icon(
          Icons.list_alt_rounded,
          color: colorScheme.primary,
          size: ResponsiveUtils.responsiveIconSize(context, 20),
        ),
      ),
    );
  }
}
