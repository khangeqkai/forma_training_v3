import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/bottom_bar_geometry.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../models/schema.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../../../powersync.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../controllers/training_session_controller.dart';

/// A rep or rest the user skipped, remembered so the skip can be undone.
class SkippedStep {
  const SkippedStep({
    required this.repIndex,
    required this.wasRest,
    required this.setIndexDB,
    required this.repIndexDB,
    required this.workRepNumber,
    required this.skippedAt,
  });

  /// Flat index into the session's repetitions.
  final int repIndex;
  final bool wasRest;

  /// 1-based set and in-set position, as stored in the breakdown rows.
  final int setIndexDB;
  final int repIndexDB;

  /// 1-based number among work reps only (what the user sees as "Rep N").
  final int workRepNumber;

  /// Rows written for this step carry a `created_at` at or after this time.
  final DateTime skippedAt;

  String get message => wasRest ? 'Rest skipped' : 'Rep $workRepNumber skipped';
}

/// Breakdown rows of a structured session that is still being recorded.
class StructuredSessionRows {
  const StructuredSessionRows._();

  /// Force (kg) from which the user counts as having started a rep. Below it
  /// the readings are sensor noise (the same threshold as HF data collection).
  static const double pullStartForceKg = 2.0;

  /// Whether a rep whose strongest reading was [maxForceKg] was started.
  static bool repWasStarted(double maxForceKg) =>
      maxForceKg >= pullStartForceKg;

  /// Maps a flat repetition index to (set index, position within the set),
  /// both 0-based; the position counts rests as well as work reps.
  static (int, int) setAndRepIndices(
      int flatIndex, TrainingProfileEntity profile) {
    var remaining = flatIndex;
    for (var setIdx = 0; setIdx < profile.sets.length; setIdx++) {
      final count = profile.sets[setIdx].repetitions.length;
      if (remaining < count) return (setIdx, remaining);
      remaining -= count;
    }
    throw StateError('Invalid rep index: $flatIndex exceeds total reps');
  }

  /// Work reps the user performed (successful or failed), not skipped ones.
  static Future<int> countPerformedWorkReps(String sessionTempId) async {
    final row = await db.get('''
      SELECT COUNT(*) AS performed FROM $trainingBreakdownLocalTable
      WHERE session_temp_id = ? AND rep_type = 'work' AND rep_outcome != 'skipped'
    ''', [sessionTempId]);
    return row['performed'] as int;
  }

  /// Records the rest in progress. It counts as completed when it ran to
  /// within a second of its planned length, otherwise as skipped.
  static Future<void> saveCurrentRest({
    required String sessionTempId,
    required TrainingProfileEntity profile,
    required TrainingSessionStateEntity state,
  }) async {
    final rest = state.currentRepetition;
    if (rest == null || rest.type != RepetitionType.rest) return;

    final (setIndex, repIndex) = setAndRepIndices(state.currentRepIndex, profile);
    final planned = rest.durationSeconds;
    final started = state.repStartTime;
    final actual = started == null
        ? planned.toDouble()
        : double.parse((DateTime.now().difference(started).inMilliseconds / 1000)
            .toStringAsFixed(1));

    await saveRestRecord(
      sessionTempId: sessionTempId,
      setIndexDB: setIndex + 1,
      repIndexDB: repIndex + 1,
      actualDurationSeconds: actual,
      outcome: actual >= planned - 1 ? 'completed' : 'skipped',
      startedAt: started,
    );
  }

  /// Records a rest period, completed or cut short.
  static Future<void> saveRestRecord({
    required String sessionTempId,
    required int setIndexDB,
    required int repIndexDB,
    required double actualDurationSeconds,
    required String outcome,
    required DateTime? startedAt,
  }) async {
    final now = DateTime.now().toIso8601String();
    await db.execute('''
      INSERT INTO $trainingBreakdownLocalTable
      (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
       actual_max_force, actual_avg_force, time_above_target_seconds,
       rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [
      const Uuid().v4(),
      sessionTempId,
      setIndexDB,
      repIndexDB,
      'rest',
      actualDurationSeconds,
      null, // no force for rest
      null,
      0,
      outcome,
      '',
      startedAt?.toIso8601String() ?? now,
      now,
      now,
    ]);
  }

  /// Records a work rep the user skipped before pulling.
  static Future<void> saveSkippedWorkRep({
    required String sessionTempId,
    required int setIndexDB,
    required int repIndexDB,
  }) async {
    final now = DateTime.now().toIso8601String();
    await db.execute('''
      INSERT INTO $trainingBreakdownLocalTable
      (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
       actual_max_force, actual_avg_force, time_above_target_seconds,
       rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [
      const Uuid().v4(),
      sessionTempId,
      setIndexDB,
      repIndexDB,
      'work',
      0, // never started
      0.0,
      0.0,
      0,
      'skipped',
      '', // no force data
      now,
      now,
      now,
    ]);
  }

  /// Removes every row written for [step] when it was skipped.
  static Future<void> deleteRowsForSkip(
    String sessionTempId,
    SkippedStep step,
  ) {
    return db.execute('''
      DELETE FROM $trainingBreakdownLocalTable
      WHERE session_temp_id = ? AND set_index = ? AND rep_index = ?
        AND created_at >= ?
    ''', [
      sessionTempId,
      step.setIndexDB,
      step.repIndexDB,
      step.skippedAt.toIso8601String(),
    ]);
  }
}

/// Shows "Rep N skipped" with an Undo action and carries the undo out.
///
/// Skipping writes its breakdown rows right away. Undo deletes exactly the
/// rows that skip wrote, then asks the page to put the session back on the
/// skipped step. The window closes by itself after [window], when the user
/// starts the next rep, or when the page leaves the workout.
class StructuredSkipUndo {
  StructuredSkipUndo({
    required this.ref,
    required this.profileId,
    required this.sessionTempId,
    required this.onRestore,
    required this.runExclusive,
  });

  static const Duration window = Duration(seconds: 4);

  final WidgetRef ref;
  final String profileId;
  final String sessionTempId;

  /// Puts the session back on the step at this flat rep index.
  final void Function(int repIndex) onRestore;

  /// Runs the undo as one of the session's step actions, so it can't
  /// overlap a rest ending or a rep being saved. Returns false (undo
  /// dropped) when another step is being handled.
  final bool Function(Future<void> Function() action) runExclusive;

  ScaffoldMessengerState? _messenger;
  ProviderSubscription<dynamic>? _watch;

  void show(BuildContext context, SkippedStep step) {
    dismiss();
    final messenger = ScaffoldMessenger.of(context);
    _messenger = messenger;
    final startIndex =
        ref.read(trainingSessionControllerProvider(profileId)).currentRepIndex;

    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(step.message),
        duration: window,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          BottomBarGeometry.of(context).contentClearance,
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _undo(step),
        ),
      ),
    );
    controller.closed.then((_) => _stopWatching());

    // Once the user is into the next rep there is nothing left to undo.
    _watch = ref.listenManual(trainingSessionControllerProvider(profileId),
        (previous, next) {
      if (next.currentRepIndex != startIndex ||
          next.isInHoldPhase ||
          next.isShowingDown ||
          !next.isActive) {
        dismiss();
      }
    });
  }

  void dismiss() {
    _stopWatching();
    _messenger?.hideCurrentSnackBar();
    _messenger = null;
  }

  void _stopWatching() {
    _watch?.close();
    _watch = null;
  }

  void _undo(SkippedStep step) {
    _stopWatching();
    runExclusive(() async {
      await StructuredSessionRows.deleteRowsForSkip(sessionTempId, step);
      onRestore(step.repIndex);
    });
  }
}
