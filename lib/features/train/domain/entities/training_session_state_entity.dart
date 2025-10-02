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
    DateTime? repStartTime,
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

  /// Get progress as "Rep X/Y"
  String get progressText {
    return 'Rep ${currentRepIndex + 1}/${repetitions.length}';
  }

  /// Calculate completed percentage
  double get progressPercentage {
    if (repetitions.isEmpty) return 0.0;
    return (currentRepIndex + 1) / repetitions.length;
  }
}
