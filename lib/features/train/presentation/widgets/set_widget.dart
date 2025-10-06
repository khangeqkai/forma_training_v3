import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import 'repetition_row_widget.dart';

class SetWidget extends StatefulWidget {
  final SetEntity set;
  final int setIndex; // 0-based index for display
  final bool isSetSelected;
  final Set<String> selectedRepIds;
  final TargetPowerMode targetPowerMode;
  final Function(String) onToggleSetSelection;
  final Function(String) onToggleRepSelection;
  final VoidCallback onAddRepetition;
  final Function(Repetition) onEditRepetition;
  final Function(String) onDeleteRepetition;
  final VoidCallback onDuplicateSet;
  final VoidCallback onDeleteSet;
  final Function(String?) onUpdateSetName;

  const SetWidget({
    super.key,
    required this.set,
    required this.setIndex,
    required this.isSetSelected,
    required this.selectedRepIds,
    required this.targetPowerMode,
    required this.onToggleSetSelection,
    required this.onToggleRepSelection,
    required this.onAddRepetition,
    required this.onEditRepetition,
    required this.onDeleteRepetition,
    required this.onDuplicateSet,
    required this.onDeleteSet,
    required this.onUpdateSetName,
  });

  @override
  State<SetWidget> createState() => _SetWidgetState();
}

class _SetWidgetState extends State<SetWidget> {

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isSetSelected
              ? colorScheme.primary
              : colorScheme.primary.withValues(alpha: 0.3),
          width: widget.isSetSelected ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          // Set header
          _buildSetHeader(context, colorScheme),

          // Repetitions list (always visible)
          // Repetitions
          if (widget.set.repetitions.isNotEmpty)
            ...widget.set.repetitions.asMap().entries.map((entry) {
              final index = entry.key;
              final repetition = entry.value;
              final isSelected = widget.selectedRepIds.contains(repetition.id);
              return RepetitionRowWidget(
                key: ValueKey(repetition.id),
                index: index + 1,
                repetition: repetition,
                isSelected: isSelected,
                targetPowerMode: widget.targetPowerMode,
                onToggleSelection: () => widget.onToggleRepSelection(repetition.id),
                onEdit: () => widget.onEditRepetition(repetition),
                onDelete: () => widget.onDeleteRepetition(repetition.id),
              );
            }),

          // Add Repetition button
          Padding(
            padding: EdgeInsets.only(
              left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: _buildAddRepetitionButton(context, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildSetHeader(BuildContext context, ColorScheme colorScheme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Row(
        children: [
          // Set checkbox with larger tap area
          InkWell(
            onTap: () => widget.onToggleSetSelection(widget.set.id),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Container(
                width: ResponsiveUtils.responsiveIconSize(context, 24),
                height: ResponsiveUtils.responsiveIconSize(context, 24),
                decoration: BoxDecoration(
                  color: widget.isSetSelected
                      ? colorScheme.primary
                      : Colors.transparent,
                  border: Border.all(
                    color: colorScheme.primary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: widget.isSetSelected
                    ? Icon(
                        Icons.check,
                        size: ResponsiveUtils.responsiveIconSize(context, 16),
                        color: colorScheme.onPrimary,
                      )
                    : null,
              ),
            ),
          ),

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Set name (non-editable)
          Expanded(
            child: Text(
              widget.set.getDisplayName(widget.setIndex),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          // Set info
          Text(
            '${widget.set.repetitionCount} reps • ${widget.set.formattedTotalDuration}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
          ),

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Delete button
          IconButton(
            onPressed: widget.onDeleteSet,
            icon: Icon(
              Icons.delete_outline,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
              color: colorScheme.error,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRepetitionButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: widget.onAddRepetition,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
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
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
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
}
