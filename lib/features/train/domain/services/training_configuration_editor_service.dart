import 'package:uuid/uuid.dart';

import '../entities/repetition_entity.dart';
import '../entities/set_entity.dart';
import '../entities/training_profile_entity.dart';
import '../entities/training_template_entity.dart';

/// Result of an editor operation that mutates both the sets list and the
/// current selection. Selection sets are returned as new immutable copies so
/// the presentation layer can swap them in via `setState` without aliasing.
class EditorState {
  final List<SetEntity> sets;
  final Set<String> selectedSetIds;
  final Set<String> selectedRepIds;

  const EditorState({
    required this.sets,
    required this.selectedSetIds,
    required this.selectedRepIds,
  });
}

/// Pure business logic for editing a training configuration's sets and
/// repetitions. Every method returns new values (no in-place mutation of the
/// inputs), keeping all set/rep transformation logic out of the widget layer.
class TrainingConfigurationEditorService {
  const TrainingConfigurationEditorService();

  static const Uuid _uuid = Uuid();

  /// kg (manual) and % (the max pull modes) targets can't be read as each
  /// other.
  static bool targetUnitChanges(TargetPowerMode from, TargetPowerMode to) =>
      (from == TargetPowerMode.manual) != (to == TargetPowerMode.manual);

  /// Whether any work repetition has a target set.
  bool hasTargetLoads(List<SetEntity> sets) => sets.any((set) => set
      .repetitions
      .any((rep) => rep.type != RepetitionType.rest && rep.targetLoad != null));

  /// Whether a work repetition has no target (it can't be trained).
  bool hasMissingTargetLoads(List<SetEntity> sets) => sets.any((set) => set
      .repetitions
      .any((rep) => rep.type != RepetitionType.rest && rep.targetLoad == null));

  /// Clears every target: they were set in the other unit.
  List<SetEntity> clearTargetLoads(List<SetEntity> sets) => [
        for (final set in sets)
          set.copyWith(repetitions: [
            for (final rep in set.repetitions) rep.copyWith(targetLoad: null),
          ]),
      ];

  /// Append a new empty set with an auto-generated name.
  List<SetEntity> addSet(List<SetEntity> sets) {
    return [
      ...sets,
      SetEntity(
        id: _uuid.v4(),
        name: null, // Auto-generated name
        repetitions: const [],
        orderIndex: sets.length,
      ),
    ];
  }

  /// Add a repetition (of [type] with the given [durationSeconds]/[targetLoad])
  /// to the set identified by [setId].
  List<SetEntity> addRepetitionToSet(
    List<SetEntity> sets, {
    required String setId,
    required RepetitionType type,
    required int durationSeconds,
    required double? targetLoad, // null for rest
  }) {
    final updated = List<SetEntity>.from(sets);
    final setIndex = updated.indexWhere((s) => s.id == setId);
    if (setIndex != -1) {
      final set = updated[setIndex];
      final updatedReps = List<RepetitionEntity>.from(set.repetitions)
        ..add(Repetition(
          id: _uuid.v4(),
          type: type,
          durationSeconds: durationSeconds,
          targetLoad: targetLoad,
        ));
      updated[setIndex] = set.copyWith(repetitions: updatedReps);
    }
    return updated;
  }

  /// Update an existing repetition's duration and target load, preserving its
  /// id and type.
  List<SetEntity> editRepetition(
    List<SetEntity> sets, {
    required Repetition repetition,
    required int durationSeconds,
    required double? targetLoad, // null for rest
  }) {
    final updated = List<SetEntity>.from(sets);
    for (int setIdx = 0; setIdx < updated.length; setIdx++) {
      final set = updated[setIdx];
      final repIndex =
          set.repetitions.indexWhere((r) => r.id == repetition.id);
      if (repIndex != -1) {
        final updatedReps = List<RepetitionEntity>.from(set.repetitions);
        updatedReps[repIndex] = Repetition(
          id: repetition.id, // Keep same ID
          type: repetition.type, // Keep same type
          durationSeconds: durationSeconds,
          targetLoad: targetLoad,
        );
        updated[setIdx] = set.copyWith(repetitions: updatedReps);
        break;
      }
    }
    return updated;
  }

  /// Remove a single repetition (and clear it from the selection).
  EditorState deleteRepetition(
    List<SetEntity> sets, {
    required String repId,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final updated = List<SetEntity>.from(sets);
    final newSelectedReps = Set<String>.from(selectedRepIds);
    for (int i = 0; i < updated.length; i++) {
      final set = updated[i];
      final updatedReps =
          set.repetitions.where((r) => r.id != repId).toList();
      if (updatedReps.length != set.repetitions.length) {
        updated[i] = set.copyWith(repetitions: updatedReps);
        newSelectedReps.remove(repId);
        break;
      }
    }
    return EditorState(
      sets: updated,
      selectedSetIds: selectedSetIds,
      selectedRepIds: newSelectedReps,
    );
  }

  /// Toggle selection of a set and all of its repetitions.
  EditorState toggleSetSelection(
    List<SetEntity> sets, {
    required String setId,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final newSelectedSets = Set<String>.from(selectedSetIds);
    final newSelectedReps = Set<String>.from(selectedRepIds);
    final set = sets.firstWhere((s) => s.id == setId);

    if (newSelectedSets.contains(setId)) {
      newSelectedSets.remove(setId);
      for (final rep in set.repetitions) {
        newSelectedReps.remove(rep.id);
      }
    } else {
      newSelectedSets.add(setId);
      for (final rep in set.repetitions) {
        newSelectedReps.add(rep.id);
      }
    }

    return EditorState(
      sets: sets,
      selectedSetIds: newSelectedSets,
      selectedRepIds: newSelectedReps,
    );
  }

  /// Toggle selection of a single repetition. Deselecting a rep also deselects
  /// its parent set (since the set is no longer fully selected).
  EditorState toggleRepSelection(
    List<SetEntity> sets, {
    required String repId,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final newSelectedSets = Set<String>.from(selectedSetIds);
    final newSelectedReps = Set<String>.from(selectedRepIds);

    if (newSelectedReps.contains(repId)) {
      newSelectedReps.remove(repId);
      for (final set in sets) {
        if (set.repetitions.any((r) => r.id == repId)) {
          newSelectedSets.remove(set.id);
          break;
        }
      }
    } else {
      newSelectedReps.add(repId);
    }

    return EditorState(
      sets: sets,
      selectedSetIds: newSelectedSets,
      selectedRepIds: newSelectedReps,
    );
  }

  /// Select every set and repetition.
  EditorState selectAll(List<SetEntity> sets) {
    return EditorState(
      sets: sets,
      selectedSetIds: sets.map((s) => s.id).toSet(),
      selectedRepIds:
          sets.expand((s) => s.repetitions).map((r) => r.id).toSet(),
    );
  }

  /// Clear all selections.
  EditorState deselectAll(List<SetEntity> sets) {
    return EditorState(
      sets: sets,
      selectedSetIds: const {},
      selectedRepIds: const {},
    );
  }

  /// Delete all currently selected sets and repetitions, then clear selection.
  EditorState deleteSelected(
    List<SetEntity> sets, {
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    // Delete selected sets
    final updated = sets
        .where((set) => !selectedSetIds.contains(set.id))
        .toList();

    // Delete selected reps from remaining sets
    for (int i = 0; i < updated.length; i++) {
      final set = updated[i];
      final updatedReps = set.repetitions
          .where((r) => !selectedRepIds.contains(r.id))
          .toList();
      if (updatedReps.length != set.repetitions.length) {
        updated[i] = set.copyWith(repetitions: updatedReps);
      }
    }

    return EditorState(
      sets: updated,
      selectedSetIds: const {},
      selectedRepIds: const {},
    );
  }

  /// Copy the current selection [copyCount] times, then clear selection.
  ///
  /// If whole sets are selected, entire sets are duplicated (restricted to the
  /// selected reps within them when individual reps are also selected). If only
  /// reps are selected, they are duplicated within their parent sets.
  EditorState copySelected(
    List<SetEntity> sets, {
    required int copyCount,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final updated = List<SetEntity>.from(sets);

    if (selectedSetIds.isNotEmpty) {
      for (int i = 0; i < copyCount; i++) {
        for (final setId in selectedSetIds) {
          final set = updated.firstWhere((s) => s.id == setId);
          // Only copy selected reps if any are selected, otherwise copy all
          final repsToCopy = selectedRepIds.isEmpty
              ? set.repetitions
              : set.repetitions
                  .where((r) => selectedRepIds.contains(r.id))
                  .toList();

          updated.add(SetEntity(
            id: _uuid.v4(),
            name: set.name,
            repetitions: repsToCopy
                .map((r) => Repetition(
                      id: _uuid.v4(),
                      type: r.type,
                      durationSeconds: r.durationSeconds,
                      targetLoad: r.targetLoad,
                    ))
                .toList(),
            orderIndex: updated.length,
          ));
        }
      }
    } else {
      // Only reps selected, copy within their parent sets
      for (int i = 0; i < copyCount; i++) {
        for (int setIdx = 0; setIdx < updated.length; setIdx++) {
          final set = updated[setIdx];
          final selectedRepsInSet = set.repetitions
              .where((r) => selectedRepIds.contains(r.id))
              .toList();

          if (selectedRepsInSet.isNotEmpty) {
            final updatedReps = List<RepetitionEntity>.from(set.repetitions);
            for (final rep in selectedRepsInSet) {
              updatedReps.add(Repetition(
                id: _uuid.v4(),
                type: rep.type,
                durationSeconds: rep.durationSeconds,
                targetLoad: rep.targetLoad,
              ));
            }
            updated[setIdx] = set.copyWith(repetitions: updatedReps);
          }
        }
      }
    }

    return EditorState(
      sets: updated,
      selectedSetIds: const {},
      selectedRepIds: const {},
    );
  }

  /// Duplicate a single set, appending the copy with fresh ids.
  List<SetEntity> duplicateSet(List<SetEntity> sets, {required String setId}) {
    final set = sets.firstWhere((s) => s.id == setId);
    return [
      ...sets,
      SetEntity(
        id: _uuid.v4(),
        name: set.name,
        repetitions: set.repetitions
            .map((r) => Repetition(
                  id: _uuid.v4(),
                  type: r.type,
                  durationSeconds: r.durationSeconds,
                  targetLoad: r.targetLoad,
                ))
            .toList(),
        orderIndex: sets.length,
      ),
    ];
  }

  /// Remove a set (and clear it from the selection).
  EditorState deleteSet(
    List<SetEntity> sets, {
    required String setId,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final newSelectedSets = Set<String>.from(selectedSetIds)..remove(setId);
    return EditorState(
      sets: sets.where((s) => s.id != setId).toList(),
      selectedSetIds: newSelectedSets,
      selectedRepIds: selectedRepIds,
    );
  }

  /// Rename a set.
  List<SetEntity> updateSetName(
    List<SetEntity> sets, {
    required String setId,
    required String? name,
  }) {
    final updated = List<SetEntity>.from(sets);
    final index = updated.indexWhere((s) => s.id == setId);
    if (index != -1) {
      updated[index] = updated[index].copyWith(name: name);
    }
    return updated;
  }

  /// Reorder sets and re-derive their order indices.
  List<SetEntity> reorderSets(
    List<SetEntity> sets, {
    required int oldIndex,
    required int newIndex,
  }) {
    final updated = List<SetEntity>.from(sets);
    int target = newIndex;
    if (target > oldIndex) {
      target -= 1;
    }
    final set = updated.removeAt(oldIndex);
    updated.insert(target, set);

    for (int i = 0; i < updated.length; i++) {
      updated[i] = updated[i].copyWith(orderIndex: i);
    }
    return updated;
  }

  /// Append the sets generated from a [template] after the existing sets,
  /// re-indexing them and clearing their names for auto-generation.
  List<SetEntity> appendTemplateSets(
    List<SetEntity> sets, {
    required TrainingTemplateEntity template,
  }) {
    final templateSets = template.generateSets();
    final startingIndex = sets.length;

    final updatedTemplateSets = templateSets.asMap().entries.map((entry) {
      return entry.value.copyWith(
        orderIndex: startingIndex + entry.key,
        name: null, // Clear hardcoded name to allow auto-generation
      );
    }).toList();

    return [...sets, ...updatedTemplateSets];
  }

  /// Build the training profile entity to persist. When [existing] is provided
  /// the profile is updated in place (preserving id/userId/createdAt); otherwise
  /// a brand new profile is created for [userId].
  TrainingProfileEntity buildProfile({
    required TrainingProfileEntity? existing,
    required String userId,
    required String name,
    required String deviceId,
    required TargetPowerMode targetPowerMode,
    required List<SetEntity> sets,
  }) {
    final now = DateTime.now();
    if (existing != null) {
      return existing.copyWith(
        name: name,
        deviceId: deviceId,
        targetPowerMode: targetPowerMode,
        sets: sets,
        updatedAt: now,
      );
    }
    return TrainingProfileEntity(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      deviceId: deviceId,
      targetPowerMode: targetPowerMode,
      sets: sets,
      createdAt: now,
      updatedAt: now,
    );
  }
}
