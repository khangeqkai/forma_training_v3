import 'training_profile_entity.dart';

/// The user's workouts. A stored workout that can't be read is counted,
/// so the list says so, instead of hiding every other workout with it.
class TrainingProfilesRead {
  const TrainingProfilesRead({
    required this.profiles,
    required this.unreadableCount,
  });

  final List<TrainingProfileEntity> profiles;
  final int unreadableCount;
}
