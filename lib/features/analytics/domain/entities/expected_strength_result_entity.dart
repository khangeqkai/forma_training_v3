import 'package:freezed_annotation/freezed_annotation.dart';

part 'expected_strength_result_entity.freezed.dart';

@freezed
class ExpectedStrengthResultEntity with _$ExpectedStrengthResultEntity {
  const factory ExpectedStrengthResultEntity({
    required double strengthKg,
    required String grade,
    required String gradeType, // 'bouldering' or 'sport'
    // Optional secondary grade info for dual display
    double? secondaryStrengthKg,
    String? secondaryGrade,
    String? secondaryGradeType,
  }) = _ExpectedStrengthResultEntity;

  const ExpectedStrengthResultEntity._();

  /// Returns true if this result contains dual grades that should be displayed separately
  bool get hasDualGrades => 
      secondaryStrengthKg != null && 
      secondaryGrade != null && 
      secondaryGradeType != null;

  /// Returns true if the grades are close enough to display on a single line
  bool get shouldDisplayAsSingleLine {
    if (!hasDualGrades) return true;
    const minSeparationKg = 5.0;
    return (strengthKg - secondaryStrengthKg!).abs() <= minSeparationKg;
  }

  /// Returns the combined grade display for single line (e.g., "V5 / 5.10a")
  String get combinedGradeDisplay {
    if (!hasDualGrades) return grade;
    return '$grade / $secondaryGrade';
  }
}