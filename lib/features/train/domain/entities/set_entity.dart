import 'package:freezed_annotation/freezed_annotation.dart';
import 'repetition_entity.dart';

part 'set_entity.freezed.dart';
part 'set_entity.g.dart';

@freezed
class SetEntity with _$SetEntity {
  const SetEntity._();

  const factory SetEntity({
    required String id,
    String? name, // null means auto-generated (Set 1, Set 2, etc.)
    required List<RepetitionEntity> repetitions,
    required int orderIndex,
  }) = _SetEntity;

  factory SetEntity.fromJson(Map<String, dynamic> json) =>
      _$SetEntityFromJson(json);

  /// Get display name (auto-generated if name is null)
  String getDisplayName(int fallbackIndex) {
    return name ?? 'Set ${fallbackIndex + 1}';
  }

  /// Calculate total duration of all repetitions in this set
  int get totalDurationSeconds {
    return repetitions.fold(0, (sum, rep) => sum + rep.durationSeconds);
  }

  /// Get formatted total duration (e.g., "5m 30s")
  String get formattedTotalDuration {
    final minutes = totalDurationSeconds ~/ 60;
    final seconds = totalDurationSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  /// Count of repetitions in this set, rests included
  int get repetitionCount => repetitions.length;

  /// Work reps only: what the app calls "reps" everywhere a user reads it
  int get workRepCount =>
      repetitions.where((rep) => rep.type != RepetitionType.rest).length;

  /// Rest periods in this set
  int get restCount => repetitionCount - workRepCount;
}
