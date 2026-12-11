import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/services/repetition_batch.dart';
import '../../domain/services/training_configuration_editor_service.dart';
import '../train_strings.dart';
import '../widgets/bulk_edit_sheet.dart';
import '../widgets/copy_count_dialog.dart';
import '../widgets/delete_repetitions_dialog.dart';
import '../widgets/repetition_sheet.dart';
import 'training_configuration_page.dart';

/// The workout editor's work on reps and sets: adding and editing reps,
/// select mode, and changing, copying or deleting a selection.
///
/// Every change goes through [TrainingConfigurationEditorService]; the page
/// owns the state.
mixin TrainingConfigurationRepActions
    on ConsumerState<TrainingConfigurationPage> {
  TrainingConfigurationEditorService get editor =>
      const TrainingConfigurationEditorService();

  // Provided by the page state.
  abstract List<SetEntity> sets;
  abstract Set<String> selectedSetIds;
  abstract Set<String> selectedRepIds;
  abstract bool selecting;
  bool get isPercentageMode;

  /// Apply an [EditorState] result. Selection sets are copied so the page
  /// keeps its own mutable instances.
  void applyEditorState(EditorState state) {
    sets = state.sets;
    selectedSetIds = Set<String>.from(state.selectedSetIds);
    selectedRepIds = Set<String>.from(state.selectedRepIds);
  }

  Future<void> handleAddRepToSet(String setId) async {
    final reps = await showCupertinoModalPopup<List<RepetitionEntity>>(
      context: context,
      builder: (_) => RepetitionSheet.add(
        isPercentageMode: isPercentageMode,
        start: NextRepStart.forSet(sets, setId),
      ),
    );
    if (reps == null || !mounted) return;
    setState(() {
      sets = editor.addRepetitions(sets, setId: setId, reps: reps);
    });
  }

  Future<void> handleEditRepetition(Repetition repetition) async {
    final choice = await showCupertinoModalPopup<RepetitionChoice>(
      context: context,
      builder: (_) => RepetitionSheet.edit(
        isPercentageMode: isPercentageMode,
        editing: repetition,
      ),
    );
    if (choice == null || !mounted) return;
    setState(() {
      sets = editor.editRepetition(
        sets,
        repetition: repetition,
        durationSeconds: choice.durationSeconds,
        targetLoad: choice.targetLoad,
      );
    });
  }

  void handleDeleteRepetition(String repId) {
    setState(() {
      applyEditorState(editor.deleteRepetition(
        sets,
        repId: repId,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
    });
  }

  void handleDuplicateSet(String setId) {
    setState(() => sets = editor.duplicateSet(sets, setId: setId));
  }

  void handleDeleteSet(String setId) {
    setState(() {
      applyEditorState(editor.deleteSet(
        sets,
        setId: setId,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
      if (sets.isEmpty) selecting = false;
    });
  }

  void handleStartSelecting() => setState(() => selecting = true);

  void handleDoneSelecting() {
    setState(() {
      applyEditorState(editor.deselectAll(sets));
      selecting = false;
    });
  }

  void handleSelectGroup(Set<String> repIds) {
    setState(() => applyEditorState(editor.selectReps(sets, repIds)));
  }

  void handleToggleSetSelection(String setId) {
    setState(() {
      applyEditorState(editor.toggleSetSelection(
        sets,
        setId: setId,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
    });
  }

  void handleToggleRepSelection(String repId) {
    setState(() {
      applyEditorState(editor.toggleRepSelection(
        sets,
        repId: repId,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
    });
  }

  Future<void> handleDeleteSelected() async {
    if (selectedSetIds.isEmpty && selectedRepIds.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => DeleteRepetitionsDialog(
        count: TrainingConfigurationEditorService.selectedCount(sets,
            selectedSetIds: selectedSetIds, selectedRepIds: selectedRepIds),
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() {
      applyEditorState(editor.deleteSelected(
        sets,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
      selecting = false;
    });
  }

  Future<void> handleCopySelected() async {
    if (selectedSetIds.isEmpty && selectedRepIds.isEmpty) return;
    final copyCount = await showCupertinoModalPopup<int>(
      context: context,
      builder: (_) => const CopyCountDialog(),
    );
    if (copyCount == null || copyCount <= 0 || !mounted) return;
    setState(() {
      applyEditorState(editor.copySelected(
        sets,
        copyCount: copyCount,
        selectedSetIds: selectedSetIds,
        selectedRepIds: selectedRepIds,
      ));
      selecting = false;
    });
  }

  /// Change hold, target or rest length of the selected reps together, then
  /// offer Undo.
  Future<void> handleEditSelected() async {
    final selected = [
      for (final set in sets)
        for (final rep in set.repetitions)
          if (selectedRepIds.contains(rep.id)) rep,
    ];
    if (selected.isEmpty) return;
    final edit = await showCupertinoModalPopup<RepetitionEdit>(
      context: context,
      builder: (_) => BulkEditSheet(
        reps: selected,
        isPercentageMode: isPercentageMode,
      ),
    );
    if (edit == null || edit.changesNothing || !mounted) return;

    final before = sets;
    final after =
        editor.editRepetitions(sets, repIds: selectedRepIds, edit: edit);
    setState(() => sets = after);

    final work = selected.where((r) => r.type != RepetitionType.rest).length;
    final what = TrainStrings.repsAndRests(
      edit.holdSeconds != null || edit.targetLoad != null ? work : 0,
      edit.restSeconds != null ? selected.length - work : 0,
    );
    SnackBarService.showSuccess(
      context,
      TrainStrings.changed(what),
      action: SnackBarAction(
        label: TrainStrings.undo,
        onPressed: () => _undoEdit(before: before, after: after),
      ),
    );
  }

  /// Puts back the sets from before a bulk edit, unless something else has
  /// changed them since.
  void _undoEdit({
    required List<SetEntity> before,
    required List<SetEntity> after,
  }) {
    if (!mounted) return;
    if (!identical(sets, after)) {
      SnackBarService.showInfo(context, TrainStrings.cantUndo);
      return;
    }
    setState(() => sets = before);
  }
}
