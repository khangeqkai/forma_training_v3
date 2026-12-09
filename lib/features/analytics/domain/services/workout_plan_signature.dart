import '../../../train/domain/entities/training_profile_entity.dart';
import '../entities/training_session_analytics_entity.dart';

/// A compact description of a workout's plan (mode, and every rep's hand,
/// length and load), so a session's plan can be compared with other runs
/// and with the workout as it is now. Equal text means the same plan.
class WorkoutPlanSignature {
  const WorkoutPlanSignature._();

  static String ofSnapshot(TrainingProfileSnapshot plan) => _join(
        plan.targetPowerMode,
        plan.sets.map((set) => set.repetitions
            .map((rep) => _rep(rep.type, rep.durationSeconds, rep.targetLoad))),
      );

  static String ofProfile(TrainingProfileEntity profile) => _join(
        profile.targetPowerMode.name,
        profile.sets.map((set) => set.repetitions.map(
            (rep) => _rep(rep.type.name, rep.durationSeconds, rep.targetLoad))),
      );

  static String _rep(String type, int seconds, double? load) =>
      '$type:$seconds:${load ?? '-'}';

  static String _join(String mode, Iterable<Iterable<String>> sets) =>
      '$mode|${sets.map((reps) => reps.join(',')).join('|')}';
}
