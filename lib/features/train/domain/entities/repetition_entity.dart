import 'package:freezed_annotation/freezed_annotation.dart';

part 'repetition_entity.freezed.dart';
part 'repetition_entity.g.dart';

enum RepetitionType {
  left,
  right,
  rest;

  String toJson() => name;

  static RepetitionType fromJson(String json) {
    switch (json) {
      case 'left':
        return RepetitionType.left;
      case 'right':
        return RepetitionType.right;
      case 'rest':
        return RepetitionType.rest;
      default:
        throw FormatException('Unknown repetition type "$json"');
    }
  }
}

enum TargetPowerMode {
  percentMaxPull,
  manual,
  percentTodaysMaxPull;

  String toJson() => name;

  static TargetPowerMode fromJson(String json) {
    switch (json) {
      case 'percentMaxPull':
        return TargetPowerMode.percentMaxPull;
      case 'manual':
        return TargetPowerMode.manual;
      case 'percentTodaysMaxPull':
        return TargetPowerMode.percentTodaysMaxPull;
      default:
        // Guessing would train against the wrong target
        throw FormatException('Unknown target power mode "$json"');
    }
  }
}

@freezed
class RepetitionEntity with _$RepetitionEntity {
  const factory RepetitionEntity({
    required String id,
    required RepetitionType type,
    required int durationSeconds,
    double? targetLoad, // null for rest
  }) = _RepetitionEntity;

  factory RepetitionEntity.fromJson(Map<String, dynamic> json) =>
      _$RepetitionEntityFromJson(json);
}

// Legacy alias for backward compatibility during migration
typedef Repetition = RepetitionEntity;
