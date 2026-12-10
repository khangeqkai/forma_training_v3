/// Why a paused training session could not resume.
///
/// The pages react differently: an expired pause ends the session, a
/// stream that did not restart means the device must be reconnected.
sealed class TrainingResumeFailure implements Exception {
  const TrainingResumeFailure();
}

/// The session was paused longer than its mode allows ([limit]).
class TrainingPauseExpired extends TrainingResumeFailure {
  const TrainingPauseExpired(this.limit);

  final Duration limit;

  @override
  String toString() =>
      'Session was paused for more than ${limit.inMinutes} minutes';
}

/// Turning notifications back on or sending the start command failed, so
/// the device is not streaming.
class TrainingStreamRestartFailed extends TrainingResumeFailure {
  const TrainingStreamRestartFailed(this.cause);

  final Object cause;

  @override
  String toString() => 'Device stream did not restart: $cause';
}
