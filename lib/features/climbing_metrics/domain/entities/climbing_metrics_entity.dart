import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../profile/domain/entities/user_profile_entity.dart';

part 'climbing_metrics_entity.freezed.dart';

@freezed
class ClimbingMetricsEntity with _$ClimbingMetricsEntity {
  const factory ClimbingMetricsEntity({
    required String id,
    required String userId,
    required Gender gender,
    required double weightKg,
    required double heightCm,
    // Dual climbing grade fields
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ClimbingMetricsEntity;

  const ClimbingMetricsEntity._();

  double get weightLbs => weightKg * 2.20462;

  double get heightFt => heightCm / 30.48;

  int get heightFtWhole => heightFt.floor();

  double get heightInches => (heightFt - heightFtWhole) * 12;

  String get heightImperialDisplay {
    final ft = heightFtWhole;
    final inches = heightInches.round();
    return "$ft' $inches\"";
  }

  /// Returns true if the user has bouldering grade information
  bool get hasBoulderingGrade =>
      boulderingScale != null &&
      boulderingGrade != null &&
      boulderingScale!.isNotEmpty &&
      boulderingGrade!.isNotEmpty;

  /// Returns true if the user has sport climbing grade information
  bool get hasSportClimbingGrade =>
      sportClimbingScale != null &&
      sportClimbingGrade != null &&
      sportClimbingScale!.isNotEmpty &&
      sportClimbingGrade!.isNotEmpty;

  /// Returns true if the user has any climbing grade information
  bool get hasAnyClimbingGrade => hasBoulderingGrade || hasSportClimbingGrade;

  /// Returns a formatted string for bouldering grade
  String? get boulderingGradeDisplay {
    if (!hasBoulderingGrade) return null;
    return '$boulderingGrade ($boulderingScale)';
  }

  /// Returns a formatted string for sport climbing grade
  String? get sportClimbingGradeDisplay {
    if (!hasSportClimbingGrade) return null;
    return '$sportClimbingGrade ($sportClimbingScale)';
  }
}
