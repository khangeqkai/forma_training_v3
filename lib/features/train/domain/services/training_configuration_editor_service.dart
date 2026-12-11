import 'package:uuid/uuid.dart';

import '../entities/repetition_entity.dart';
import '../entities/set_entity.dart';
import '../entities/training_profile_entity.dart';
import '../entities/training_template_entity.dart';
import 'repetition_batch.dart';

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

  /// Append [reps] (already built, with their own ids) to the end of the
  /// set identified by [setId].
  List<SetEntity> addRepetitions(
    List<SetEntity> sets, {
    required String setId,
    required List<RepetitionEntity> reps,
  }) =>
      [
        for (final set in sets)
          set.id == setId
              ? set.copyWith(repetitions: [...set.repetitions, ...reps])
              : set,
      ];

  /// A new id for a rep built outside this service.
  static String newRepId() => _uuid.v4();

  /// Apply [edit] to the reps in [repIds]: hold and target to work reps,
  /// length to rests. Values the edit leaves null are kept.
  List<SetEntity> editRepetitions(
    List<SetEntity> sets, {
    required Set<String> repIds,
    required RepetitionEdit edit,
  }) =>
      [
        for (final set in sets)
          set.copyWith(repetitions: [
            for (final rep in set.repetitions)
              if (!repIds.contains(rep.id))
                rep
              else if (rep.type == RepetitionType.rest)
                rep.copyWith(
                    durationSeconds: edit.restSeconds ?? rep.durationSeconds)
              else
                rep.copyWith(
                  durationSeconds: edit.holdSeconds ?? rep.durationSeconds,
                  targetLoad: edit.targetLoad ?? rep.targetLoad,
                ),
          ]),
      ];

  /// Select exactly the reps in [repIds]. A set counts as selected (and is
  /// copied whole) when every one of its reps is.
  EditorState selectReps(List<SetEntity> sets, Set<String> repIds) =>
      EditorState(
        sets: sets,
        selectedSetIds: {
          for (final set in sets)
            if (set.repetitions.isNotEmpty &&
                set.repetitions.every((r) => repIds.contains(r.id)))
              set.id,
        },
        selectedRepIds: Set<String>.from(repIds),
      );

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
      // Ticking a set's last rep selects the set, as a quick pick does
      for (final set in sets) {
        if (set.repetitions.any((r) => r.id == repId) &&
            set.repetitions.every((r) => newSelectedReps.contains(r.id))) {
          newSelectedSets.add(set.id);
          break;
        }
      }
    }

    return EditorState(
      sets: sets,
      selectedSetIds: newSelectedSets,
      selectedRepIds: newSelectedReps,
    );
  }

  /// How many items are selected: the reps, plus selected sets that hold
  /// none (a selected set's reps are already among the reps).
  static int selectedCount(List<SetEntity> sets,
          {required Set<String> selectedSetIds,
          required Set<String> selectedRepIds}) =>
      selectedRepIds.length +
      sets
          .where((s) => s.repetitions.isEmpty && selectedSetIds.contains(s.id))
          .length;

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
  /// Selected whole sets are duplicated as new sets at the end, in display
  /// order. Reps selected individually in sets that are not themselves selected
  /// are duplicated within their parent sets, at the end of each. Both kinds
  /// are copied when the selection mixes them.
  EditorState copySelected(
    List<SetEntity> sets, {
    required int copyCount,
    required Set<String> selectedSetIds,
    required Set<String> selectedRepIds,
  }) {
    final updated = List<SetEntity>.from(sets);
    // Display order, not the order the user tapped
    final wholeSets =
        sets.where((s) => selectedSetIds.contains(s.id)).toList();

    for (int i = 0; i < copyCount; i++) {
      for (final set in wholeSets) {
        updated.add(SetEntity(
          id: _uuid.v4(),
          name: set.name,
          repetitions: set.repetitions.map(_copyRep).toList(),
          orderIndex: updated.length,
        ));
      }

      // Reps picked one by one, in sets that are not copied whole
      for (int setIdx = 0; setIdx < sets.length; setIdx++) {
        final set = sets[setIdx];
        if (selectedSetIds.contains(set.id)) continue;
        final picked =
            set.repetitions.where((r) => selectedRepIds.contains(r.id));
        if (picked.isEmpty) continue;
        updated[setIdx] = updated[setIdx].copyWith(
          repetitions: [
            ...updated[setIdx].repetitions,
            ...picked.map(_copyRep),
          ],
        );
      }
    }

    return EditorState(
      sets: updated,
      selectedSetIds: const {},
      selectedRepIds: const {},
    );
  }

  RepetitionEntity _copyRep(RepetitionEntity r) => Repetition(
        id: _uuid.v4(),
        type: r.type,
        durationSeconds: r.durationSeconds,
        targetLoad: r.targetLoad,
      );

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
