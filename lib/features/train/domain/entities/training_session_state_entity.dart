import 'package:freezed_annotation/freezed_annotation.dart';
import 'repetition_entity.dart';

part 'training_session_state_entity.freezed.dart';

@freezed
class TrainingSessionStateEntity with _$TrainingSessionStateEntity {
  const TrainingSessionStateEntity._();

  const factory TrainingSessionStateEntity({
    required String profileId,
    required List<RepetitionEntity> repetitions,
    @Default(0) int currentRepIndex,
    @Default(false) bool isActive,
    @Default(false) bool isCompleted,
    @Default(false) bool isInHoldPhase,
    @Default(false) bool isShowingDown,
    @Default(false) bool isFailedDown,
    @Default(false) bool isInRestPhase,
    @Default(false) bool shouldShowInitialPull,
    @Default(0) int remainingHoldTime,
    @Default(0) int remainingRestTime,
    DateTime? sessionStartTime,  // Set once when session starts (never resets)
    DateTime? repStartTime,       // Reset per-rep
    @Default(false) bool skipRepTriggered,
  }) = _TrainingSessionStateEntity;

  /// Get current repetition
  RepetitionEntity? get currentRepetition {
    if (currentRepIndex >= 0 && currentRepIndex < repetitions.length) {
      return repetitions[currentRepIndex];
    }
    return null;
  }

  /// Get current hand type from current repetition
  RepetitionType? get currentHandType => currentRepetition?.type;

  /// Check if current rep is a rest rep
  bool get isCurrentRepRest => currentRepetition?.type == RepetitionType.rest;

  /// Get progress as "Rep X/Y" (generic - used when both hands shown together)
  String get progressText {
    return 'Rep ${currentRepIndex + 1}/${repetitions.length}';
  }

  /// Get left hand progress as "X/Y"
  String get leftHandProgressText {
    final leftReps = repetitions.where((r) => r.type == RepetitionType.left).toList();
    final completedLeftReps = repetitions
        .take(currentRepIndex)
        .where((r) => r.type == RepetitionType.left)
        .length;

    // If current rep is left, add 1 to completed count
    final currentCount = currentHandType == RepetitionType.left
        ? completedLeftReps + 1
        : completedLeftReps;

    return '$currentCount/${leftReps.length}';
  }

  /// Get right hand progress as "X/Y"
  String get rightHandProgressText {
    final rightReps = repetitions.where((r) => r.type == RepetitionType.right).toList();
    final completedRightReps = repetitions
        .take(currentRepIndex)
        .where((r) => r.type == RepetitionType.right)
        .length;

    // If current rep is right, add 1 to completed count
    final currentCount = currentHandType == RepetitionType.right
        ? completedRightReps + 1
        : completedRightReps;

    return '$currentCount/${rightReps.length}';
  }

  /// Calculate completed percentage
  double get progressPercentage {
    if (repetitions.isEmpty) return 0.0;
    return (currentRepIndex + 1) / repetitions.length;
  }
}
