import '../../../device/domain/entities/training_session_entity.dart';
import '../entities/training_common_enums.dart';

/// The hand a max pull or Playground session starts on; null for a mode
/// that picks its hand per rep (structured workouts).
///
/// The training controller outlives a session, so the page sets this at
/// every start: a hand left from an earlier session must not carry over.
HandSelection? trainingStartHand(
    String trainingType, TargetHands? targetHands) {
  switch (trainingType) {
    case 'max_pull':
      return switch (targetHands) {
        TargetHands.left => HandSelection.left,
        // Both hands, or none chosen: right first
        TargetHands.right || TargetHands.both || null => HandSelection.right,
      };
    case 'playground':
      return HandSelection.left;
    default:
      return null;
  }
}
