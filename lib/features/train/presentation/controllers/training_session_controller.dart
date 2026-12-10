import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../../domain/entities/training_profile_entity.dart';

part 'training_session_controller.g.dart';

@riverpod
class TrainingSessionController extends _$TrainingSessionController {
  @override
  TrainingSessionStateEntity build(String profileId) {
    return TrainingSessionStateEntity(
      profileId: profileId,
      repetitions: const [],
    );
  }

  /// Initialize training session with profile data
  void initialize(TrainingProfileEntity profile) {
    state = TrainingSessionStateEntity(
      profileId: profile.id,
      repetitions: profile.allRepetitions,
      currentRepIndex: 0,
      shouldShowInitialPull: true,
    );
  }

  /// Start training session
  void startTraining() {
    final now = DateTime.now();
    state = state.copyWith(
      isActive: true,
      currentRepIndex: 0,
      sessionStartTime: now,  // Set once for entire session
      repStartTime: now,       // Also set for first rep
      shouldShowInitialPull: true,
    );
  }

  /// Update hold timer state
  void startHoldPhase(int durationSeconds) {
    state = state.copyWith(
      isInHoldPhase: true,
      remainingHoldTime: durationSeconds,
      shouldShowInitialPull: false,
    );
  }

  /// Update remaining hold time
  void updateRemainingHoldTime(int seconds) {
    state = state.copyWith(remainingHoldTime: seconds);
  }

  /// Show DOWN state
  void showDownState({bool isFailed = false}) {
    // A rep that failed stays failed: success never overwrites it
    final stillFailed = state.isShowingDown && state.isFailedDown;
    state = state.copyWith(
      isShowingDown: true,
      isFailedDown: isFailed || stillFailed,
      isInHoldPhase: false,
      remainingHoldTime: 0,
    );
  }

  /// Hide DOWN state and reset
  void hideDownState() {
    state = state.copyWith(
      isShowingDown: false,
      isFailedDown: false,
    );
  }

  /// Start rest phase
  void startRestPhase(int durationSeconds) {
    state = state.copyWith(
      isInRestPhase: true,
      remainingRestTime: durationSeconds,
      isInHoldPhase: false,
      isShowingDown: false,
      isFailedDown: false,
      remainingHoldTime: 0,
    );
  }

  /// Update remaining rest time
  void updateRemainingRestTime(int seconds) {
    state = state.copyWith(remainingRestTime: seconds);
  }

  /// Stop rest phase
  void stopRestPhase() {
    state = state.copyWith(
      isInRestPhase: false,
      remainingRestTime: 0,
    );
  }

  /// Complete current repetition and move to next
  void completeCurrentRep() {
    final nextIndex = state.currentRepIndex + 1;

    if (nextIndex >= state.repetitions.length) {
      // Training completed
      state = state.copyWith(
        isCompleted: true,
        isActive: false,
      );
    } else {
      // Move to next rep (sessionStartTime preserved, repStartTime reset)
      state = state.copyWith(
        currentRepIndex: nextIndex,
        repStartTime: DateTime.now(),  // Reset for new rep
        // sessionStartTime NOT included - preserves original value
        shouldShowInitialPull: true,
        isInHoldPhase: false,
        isShowingDown: false,
        isFailedDown: false,
        isInRestPhase: false,
        remainingHoldTime: 0,
        remainingRestTime: 0,
      );
    }
  }

  /// Reset initial pull flag
  void resetInitialPullFlag() {
    state = state.copyWith(shouldShowInitialPull: false);
  }

  /// Reset to start of current rep (used when resuming from background during non-rest phase)
  void resetToStartOfCurrentRep() {
    state = state.copyWith(
      repStartTime: DateTime.now(),  // Reset rep timer
      // sessionStartTime NOT included - preserves original session start
      shouldShowInitialPull: true,
      isInHoldPhase: false,
      isShowingDown: false,
      isFailedDown: false,
      remainingHoldTime: 0,
    );
  }

  /// Continue the rest in progress after a pause. The time rested before
  /// the pause counts (planned length minus what was left), the paused time
  /// does not, so the saved rest is never cut to the part after the resume.
  void resumeRestAfterPause() {
    final rest = state.currentRepetition;
    if (rest == null || !state.isInRestPhase) {
      throw StateError('No rest is in progress to resume');
    }
    final restedBefore = rest.durationSeconds - state.remainingRestTime;
    state = state.copyWith(
      repStartTime: DateTime.now().subtract(Duration(seconds: restedBefore)),
    );
  }

  /// Revert to a specific rep index (used when rep progressed during background pause)
  void revertToRepIndex(int repIndex) {
    if (repIndex >= 0 && repIndex < state.repetitions.length) {
      state = state.copyWith(
        currentRepIndex: repIndex,
        repStartTime: DateTime.now(),  // Reset rep timer
        // sessionStartTime NOT included - preserves original session start
        shouldShowInitialPull: true,
        isInHoldPhase: false,
        isShowingDown: false,
        isFailedDown: false,
        isInRestPhase: false,
        remainingHoldTime: 0,
        remainingRestTime: 0,
      );
    }
  }

  /// Pause animation (out of zone)
  void pauseAnimation() {
    // Animation state managed by widget, this is for controller awareness
  }

  /// Resume animation (back in zone)
  void resumeAnimation() {
    // Animation state managed by widget, this is for controller awareness
  }

  /// Reset training session
  void resetSession() {
    state = TrainingSessionStateEntity(
      profileId: state.profileId,
      repetitions: state.repetitions,
    );
  }
}
