import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/services/repetition_batch.dart';
import '../../domain/services/repetition_format_service.dart';
import '../../domain/services/training_configuration_editor_service.dart';
import 'set_widget.dart';
import '../train_strings.dart';

/// The workout's sets in the editor.
///
/// One total line (sets, reps, duration) with Select on top, no box of its
/// own. In select mode: how many are
/// selected, Done, quick picks (all, reps, rests by length) and Delete,
/// Copy and Edit for the selection.
class RepetitionMatrixWidget extends StatelessWidget {
  final List<SetEntity> sets;
  final Set<String> selectedSetIds;
  final Set<String> selectedRepIds;
  final bool selecting;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onAddSet;
  final VoidCallback? onLoadTemplate;
  final VoidCallback onStartSelecting;
  final VoidCallback onDoneSelecting;
  final ValueChanged<Set<String>> onSelectGroup;
  final ValueChanged<String> onToggleSetSelection;
  final ValueChanged<String> onToggleRepSelection;
  final VoidCallback onDeleteSelected;
  final VoidCallback onCopySelected;
  final VoidCallback onEditSelected;
  final ValueChanged<String> onAddRepToSet;
  final ValueChanged<Repetition> onEditRepetition;
  final ValueChanged<String> onDuplicateSet;
  final ValueChanged<String> onDeleteSet;
  final void Function(int oldIndex, int newIndex) onReorderSets;

  const RepetitionMatrixWidget({
    super.key,
    required this.sets,
    required this.selectedSetIds,
    required this.selectedRepIds,
    required this.selecting,
    required this.targetPowerMode,
    required this.onAddSet,
    this.onLoadTemplate,
    required this.onStartSelecting,
    required this.onDoneSelecting,
    required this.onSelectGroup,
    required this.onToggleSetSelection,
    required this.onToggleRepSelection,
    required this.onDeleteSelected,
    required this.onCopySelected,
    required this.onEditSelected,
    required this.onAddRepToSet,
    required this.onEditRepetition,
    required this.onDuplicateSet,
    required this.onDeleteSet,
    required this.onReorderSets,
  });

  int get _workRepCount => sets.fold(0, (sum, set) => sum + set.workRepCount);

  int get _totalSeconds =>
      sets.fold(0, (sum, set) => sum + set.totalDurationSeconds);

  /// Selected reps, plus selected sets that have none.
  int get _selectedCount => TrainingConfigurationEditorService.selectedCount(
      sets,
      selectedSetIds: selectedSetIds,
      selectedRepIds: selectedRepIds);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacingMd = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final spacingSm = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sets.isNotEmpty) _buildHeader(context, colorScheme),
          if (selecting) ...[
            _buildPicks(context),
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacingMd),
              child: _buildActions(context, colorScheme),
            ),
          ],
          if (sets.isNotEmpty)
            ReorderableListWrapper<SetEntity>(
              items: sets,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, set, index) => SetWidget(
                key: ValueKey(set.id),
                set: set,
                setIndex: index,
                isSetSelected: selectedSetIds.contains(set.id),
                selecting: selecting,
                selectedRepIds: selectedRepIds,
                targetPowerMode: targetPowerMode,
                onToggleSetSelection: onToggleSetSelection,
                onToggleRepSelection: onToggleRepSelection,
                onAddRepetition: () => onAddRepToSet(set.id),
                onEditRepetition: onEditRepetition,
                onDuplicateSet: () => onDuplicateSet(set.id),
                onDeleteSet: () => onDeleteSet(set.id),
              ),
              onReorder: onReorderSets,
            ),
          Padding(
            padding: EdgeInsets.only(top: spacingSm),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAddSet,
                    icon: const Icon(Icons.add),
                    label: const Text(TrainStrings.addSet),
                  ),
                ),
                if (onLoadTemplate != null) ...[
                  SizedBox(width: spacingSm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onLoadTemplate,
                      icon: const Icon(Icons.list_alt_rounded),
                      label: const Text(TrainStrings.template),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: AppComponentHeights.buttonMedium,
      child: Row(
        children: [
          Expanded(
            child: Text(
              selecting
                  ? TrainStrings.selectedCount(_selectedCount)
                  : TrainStrings.workoutSummary(
                      sets.length,
                      _workRepCount,
                      RepetitionFormatService.formatTotalDuration(
                          _totalSeconds)),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: selecting ? onDoneSelecting : onStartSelecting,
            style: TextButton.styleFrom(foregroundColor: colorScheme.tertiary),
            child: Text(selecting ? TrainStrings.done : TrainStrings.select),
          ),
        ],
      ),
    );
  }

  Widget _buildPicks(BuildContext context) {
    final groups = RepGroup.of(sets);
    return Wrap(
      spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      children: [
        for (final group in groups)
          FilterChip(
            label: Text(switch (group.kind) {
              RepGroupKind.all => TrainStrings.pickAll(group.ids.length),
              RepGroupKind.work => TrainStrings.pickReps(group.ids.length),
              RepGroupKind.rest =>
                TrainStrings.pickRests(group.restSeconds!, group.ids.length),
            }),
            selected: group.ids.length == selectedRepIds.length &&
                group.ids.containsAll(selectedRepIds),
            onSelected: (on) => on ? onSelectGroup(group.ids) : onSelectGroup({}),
          ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, ColorScheme colorScheme) {
    final hasSelection = _selectedCount > 0;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: hasSelection ? onDeleteSelected : null,
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text(TrainStrings.delete),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: OutlinedButton(
            onPressed: hasSelection ? onCopySelected : null,
            child: const Text(TrainStrings.copy),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: FilledButton(
            onPressed: selectedRepIds.isNotEmpty ? onEditSelected : null,
            child: const Text(TrainStrings.edit),
          ),
        ),
      ],
    );
  }
}
