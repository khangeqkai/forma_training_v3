import 'package:freezed_annotation/freezed_annotation.dart';
import 'repetition_entity.dart';

part 'training_profile_entity.freezed.dart';
part 'training_profile_entity.g.dart';

@freezed
class TrainingProfileEntity with _$TrainingProfileEntity {
  const TrainingProfileEntity._();

  const factory TrainingProfileEntity({
    required String id,
    required String userId,
    required String name,
    required String deviceId,
    required TargetPowerMode targetPowerMode,
    required List<RepetitionEntity> repetitions,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TrainingProfileEntity;

  factory TrainingProfileEntity.fromJson(Map<String, dynamic> json) =>
      _$TrainingProfileEntityFromJson(json);

  /// Calculate total duration of all repetitions
  int get totalDurationSeconds {
    return repetitions.fold(0, (sum, rep) => sum + rep.durationSeconds);
  }

  /// Get formatted total duration (e.g., "5m 30s")
  String get formattedTotalDuration {
    final minutes = totalDurationSeconds ~/ 60;
    final seconds = totalDurationSeconds % 60;
    return '~${minutes}m ${seconds}s';
  }

  /// Count of repetitions
  int get repetitionCount => repetitions.length;
}
