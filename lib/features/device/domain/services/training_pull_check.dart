import '../entities/training_session_entity.dart';

/// Force above which the user counts as pulling (kg): hands can't be swapped
/// and the session can't be left while above it.
const double pullThresholdKg = 5.0;

/// Whether the user is pulling now.
///
/// The one place this is decided: the training page (Back), the hand
/// selection widget and [TrainingModeController.selectHand] all ask it. The
/// last reading is stale once the session is paused or its device link has a
/// problem, so then nobody is known to be pulling.
bool isPulling(TrainingModeState state, {required bool linkHasProblem}) {
  if (state.isBackgroundPaused || linkHasProblem) return false;
  final currentValue = state.currentSession?.currentValue ?? 0.0;
  return currentValue > pullThresholdKg;
}
