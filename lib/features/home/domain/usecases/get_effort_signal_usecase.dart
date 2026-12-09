import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../../../analytics/domain/services/workout_plan_signature.dart';
import '../../../train/domain/repositories/training_profile_repository.dart';
import '../entities/effort_signal_entity.dart';
import '../services/effort_signal_service.dart';

/// The effort signal, kept only while it still applies to the workout as it
/// is now: a workout edited or deleted since those runs gets no signal,
/// because the runs no longer describe it.
class GetEffortSignalUseCase {
  const GetEffortSignalUseCase(this._profiles, this._service);

  final TrainingProfileRepository _profiles;
  final EffortSignalService _service;

  /// Throws when the workout can't be loaded to check it.
  Future<EffortSignalEntity?> call(
    List<SessionPerformanceEntity> sessions,
    DateTime now,
  ) async {
    final signal = _service.evaluate(sessions, now: now);
    if (signal == null) return null;

    final result = await _profiles.getTrainingProfile(signal.profileId);
    final profile = result.fold(
      (failure) => throw StateError(failure.message),
      (profile) => profile,
    );
    if (profile == null) return null;
    final unchanged = WorkoutPlanSignature.ofProfile(profile) ==
        signal.runs.first.planSignature;
    return unchanged ? signal : null;
  }
}
