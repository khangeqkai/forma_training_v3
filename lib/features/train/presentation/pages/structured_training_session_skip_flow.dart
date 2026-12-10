import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../controllers/training_session_controller.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../utils/rep_outcome.dart';
import '../utils/structured_session_skip.dart';
import 'structured_training_session_rep_flow.dart';

/// Skipping a rep or rest of a live structured session, and undoing a skip.
mixin StructuredTrainingSkipFlow on StructuredTrainingRepFlow {
  @override
  Future<void> handleSkip() async {
    // Everything of the rep in progress stops before anything is awaited
    cancelRepTimers();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final skippedAt = DateTime.now();
    final skippedIndex = sessionState.currentRepIndex;
    final skippedWasRest = sessionState.isInRestPhase;

    if (skippedWasRest) {
      // The same ending as a rest timer running out, including a device
      // lost during the rest
      await endRest();
    } else {
      await finishRep(RepEnd.skipped);
    }
    if (!mounted) return;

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
    setState(cancelRepTimers);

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
