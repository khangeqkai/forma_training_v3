import '../entities/training_session_entity.dart';

/// Zeroes the readout: the force shown now becomes the new zero.
///
/// Pure and synchronous, so it always works on the live state and never
/// writes back a copy taken before an await. Before a max pull or
/// playground session exists (it is created on the first pull) the offset
/// is kept in [TrainingModeState.pendingTareOffset] and handed to the
/// session when it is created.
class TrainingTareService {
  const TrainingTareService();

  static const _tareableModes = {'max_pull', 'playground', 'structured_training'};

  /// Throws [StateError] when training is not running, the session is paused
  /// or its device link has a problem (the shown force is then out of date,
  /// and taring it would move the zero), or no reading has arrived yet.
  TrainingModeState tare(TrainingModeState state,
      {required bool linkHasProblem}) {
    if (!state.isTrainingActive || !_tareableModes.contains(state.trainingType)) {
      throw StateError('Tare is only available during active training');
    }

    if (state.isBackgroundPaused || linkHasProblem) {
      throw StateError('The reading is out of date: wait for the device, then zero');
    }

    final session = state.currentSession;
    if (session != null) {
      // currentValue already has the old offset taken off, so add it on
      return state.copyWith(
        currentSession: session.copyWith(
          tareOffset: session.tareOffset + session.currentValue,
          currentValue: 0.0,
        ),
      );
    }

    final readings = state.recentDataBuffer;
    if (readings.isEmpty) {
      throw StateError('No reading from the device yet to zero');
    }
    // The reading shown is already net of the pending offset; it reads 0
    // now, so a second tap before the next packet adds nothing
    return state.copyWith(
      pendingTareOffset: state.pendingTareOffset + readings.last,
      recentDataBuffer: [...readings.take(readings.length - 1), 0.0],
    );
  }
}
