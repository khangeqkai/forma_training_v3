import 'package:flutter/material.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../controllers/training_session_controller.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../utils/structured_session_skip.dart';
import 'structured_training_session_rep_flow.dart';

/// Skipping a rep or rest of a live structured session, and undoing a skip.
mixin StructuredTrainingSkipFlow on StructuredTrainingRepFlow {
  @override
  Future<void> handleSkip() async {
    // Cancel all timers
    animationService.cancelAllTimers();
    isInGracePeriod = false;

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final skippedAt = DateTime.now();
    final skippedIndex = sessionState.currentRepIndex;
    final skippedWasRest = sessionState.isInRestPhase;

    if (sessionState.isInRestPhase) {
      // ✅ Skip rest - save rest breakdown record with 'skipped' status
      await saveOrReport(recorder.saveRest);
      if (!mounted) return;

      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .stopRestPhase();
      moveToNextRep();
    } else {
      // ✅ Check if user actually started pulling (reached 2kg threshold)
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      final maxForce = trainingController.getRepMaxForce();
      // The hold already succeeded (green "release" state): save it as the
      // success it is, whatever the skip button says.
      final holdSucceeded =
          sessionState.isShowingDown && !sessionState.isFailedDown;

      // Use 2kg threshold to filter sensor noise (same threshold as HF data collection)
      // If max force >= 2kg, HF collection started - save as failed
      // If max force < 2kg, user never pulled (just sensor noise) - save as skipped
      if (maxForce >= StructuredSessionRows.pullStartForceKg) {
        // Rep started (user pulled >= 2kg) - save as failed, unless the
        // hold had already succeeded
        debugPrint(
            '⏭️ [Skip] Rep started (maxForce=$maxForce kg) - saving as ${holdSucceeded ? "success" : "failed"}');
        await completeRep(isFailed: !holdSucceeded);
      } else {
        // Rep never started (maxForce < 2kg, sensor noise) - save as skipped with 0.0 metrics
        debugPrint(
            '⏭️ [Skip] Rep never started (maxForce=$maxForce kg < 2kg) - saving as skipped');
        await saveOrReport(recorder.saveSkippedWorkRep);
        if (!mounted) return;
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .hideDownState();
        moveToNextRep();
      }
    }

    offerSkipUndo(skippedIndex, skippedWasRest, skippedAt);
  }

  /// Shows "Rep N skipped / Undo" once a skip has moved the session on.
  void offerSkipUndo(int skippedIndex, bool wasRest, DateTime skippedAt) {
    final after =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    // Nothing to undo when the skip did not advance, or ended the workout.
    if (!mounted ||
        sessionEnding ||
        after.isCompleted ||
        after.currentRepIndex == skippedIndex) {
      return;
    }
    final (setIndex, repIndex) =
        StructuredSessionRows.setAndRepIndices(skippedIndex, widget.profile);
    final workRepNumber = after.repetitions
        .take(skippedIndex + 1)
        .where((rep) => rep.type != RepetitionType.rest)
        .length;
    skipUndo.show(
      context,
      SkippedStep(
        repIndex: skippedIndex,
        wasRest: wasRest,
        setIndexDB: setIndex + 1,
        repIndexDB: repIndex + 1,
        workRepNumber: workRepNumber,
        skippedAt: skippedAt,
      ),
    );
  }

  /// Undo: put the session back on the skipped rep or rest, as if untouched.
  void restoreSkippedStep(int repIndex) {
    if (!mounted) return;
    animationService.cancelAllTimers();
    isInGracePeriod = false;
    setState(() {
      hasReachedThreshold = false;
      holdTimerStarted = false;
    });

    final session =
        ref.read(trainingSessionControllerProvider(widget.profile.id).notifier);
    session.stopRestPhase();
    session.hideDownState();
    ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
    ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();

    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    trainingController.resetForNextRep();
    trainingController.clearStaleData();

    session.revertToRepIndex(repIndex);
    final restored =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (restored.currentRepetition?.type == RepetitionType.rest) {
      startRestPhase();
    }
  }
}
