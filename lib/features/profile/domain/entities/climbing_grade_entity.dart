import 'package:freezed_annotation/freezed_annotation.dart';

part 'climbing_grade_entity.freezed.dart';

@freezed
class ClimbingGradeEntity with _$ClimbingGradeEntity {
  const factory ClimbingGradeEntity({
    required ClimbingType climbingType,
    required String scale,
    required String grade,
  }) = _ClimbingGradeEntity;

  const ClimbingGradeEntity._();
}

@freezed
class ClimbingType with _$ClimbingType {
  const factory ClimbingType.bouldering() = _Bouldering;
  const factory ClimbingType.sportClimbing() = _SportClimbing;

  const ClimbingType._();

  String get displayName {
    return when(
      bouldering: () => 'Bouldering',
      sportClimbing: () => 'Sport Climbing',
    );
  }

  String get value {
    return when(
      bouldering: () => 'bouldering',
      sportClimbing: () => 'sport_climbing',
    );
  }

  static ClimbingType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'bouldering':
        return const ClimbingType.bouldering();
      case 'sport_climbing':
        return const ClimbingType.sportClimbing();
      default:
        throw ArgumentError('Invalid climbing type value: $value');
    }
  }
}

class ClimbingGradeData {
  final String scale;
  final String grade;

  const ClimbingGradeData({
    required this.scale,
    required this.grade,
  });
}