import 'package:freezed_annotation/freezed_annotation.dart';
import 'repetition_entity.dart';
import 'set_entity.dart';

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
    required List<SetEntity> sets,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TrainingProfileEntity;

  factory TrainingProfileEntity.fromJson(Map<String, dynamic> json) =>
      _$TrainingProfileEntityFromJson(json);

  /// Calculate total duration of all sets and repetitions
  int get totalDurationSeconds {
    return sets.fold(0, (sum, set) => sum + set.totalDurationSeconds);
  }

  /// Get formatted total duration (e.g., "5m 30s")
  String get formattedTotalDuration {
    final minutes = totalDurationSeconds ~/ 60;
    final seconds = totalDurationSeconds % 60;
    return '~${minutes}m ${seconds}s';
  }

  /// Count of all repetitions across all sets
  int get repetitionCount {
    return sets.fold(0, (sum, set) => sum + set.repetitionCount);
  }

  /// Count of WORK repetitions only (excluding rest periods)
  int get workRepCount {
    return allRepetitions.where((rep) => rep.type != RepetitionType.rest).length;
  }

  /// Count of rest periods
  int get restPeriodCount {
    return allRepetitions.where((rep) => rep.type == RepetitionType.rest).length;
  }

  /// Count of sets
  int get setCount => sets.length;

  /// Get all repetitions flattened from all sets (for backward compatibility)
  List<RepetitionEntity> get allRepetitions {
    return sets.expand((set) => set.repetitions).toList();
  }
}
