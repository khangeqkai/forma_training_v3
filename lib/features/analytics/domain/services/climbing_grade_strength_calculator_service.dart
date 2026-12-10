import '../entities/climbing_grades.dart';
import '../../../train/domain/services/finger_strength_lookup_service.dart';
import '../entities/expected_strength_result_entity.dart';

class ClimbingGradeStrengthCalculatorService {
  final FingerStrengthLookupService _fingerStrengthLookupService;

  ClimbingGradeStrengthCalculatorService(this._fingerStrengthLookupService);

  /// Calculates the expected finger strength in kg based on the user's highest climbing grade and body weight
  /// Returns the higher of bouldering or sport climbing expected strength if user has both grades.
  ///
  /// Null only when no grade has a benchmark. A benchmark table that can't
  /// be loaded throws: it is not the same as "no benchmark".
  Future<ExpectedStrengthResultEntity?> calculateExpectedStrengthWithGrade({
    required ClimbingGrades grades,
    required double bodyWeightKg,
  }) async {
    double? boulderingExpectedKg;
    double? sportExpectedKg;

    // Calculate bouldering expected strength if user has bouldering grade
    if (grades.hasBouldering) {
      boulderingExpectedKg = await _calculateBoulderingExpectedStrength(
        grades: grades,
        bodyWeightKg: bodyWeightKg,
      );
    }

    // Calculate sport climbing expected strength if user has sport grade
    if (grades.hasSport) {
      sportExpectedKg = await _calculateSportExpectedStrength(
        grades: grades,
        bodyWeightKg: bodyWeightKg,
      );
    }

    // Return dual grades with smart separation logic
    if (boulderingExpectedKg != null && sportExpectedKg != null) {
      // Always put the higher strength as primary, lower as secondary
      if (boulderingExpectedKg > sportExpectedKg) {
        return ExpectedStrengthResultEntity(
          strengthKg: boulderingExpectedKg,
          grade: grades.boulderingGrade!,
          gradeType: 'bouldering',
          secondaryStrengthKg: sportExpectedKg,
          secondaryGrade: grades.sportGrade!,
          secondaryGradeType: 'sport',
        );
      } else {
        return ExpectedStrengthResultEntity(
          strengthKg: sportExpectedKg,
          grade: grades.sportGrade!,
          gradeType: 'sport',
          secondaryStrengthKg: boulderingExpectedKg,
          secondaryGrade: grades.boulderingGrade!,
          secondaryGradeType: 'bouldering',
        );
      }
    } else if (boulderingExpectedKg != null) {
      return ExpectedStrengthResultEntity(
        strengthKg: boulderingExpectedKg,
        grade: grades.boulderingGrade!,
        gradeType: 'bouldering',
      );
    } else if (sportExpectedKg != null) {
      return ExpectedStrengthResultEntity(
        strengthKg: sportExpectedKg,
        grade: grades.sportGrade!,
        gradeType: 'sport',
      );
    } else {
      return null;
    }
  }

  Future<double?> _calculateBoulderingExpectedStrength({
    required ClimbingGrades grades,
    required double bodyWeightKg,
  }) async {
    final strengthByScale =
        await _fingerStrengthLookupService.loadBoulderingStrengthData();

    // Use the user's selected bouldering scale, not hardcoded V-scale
    final scaleData = strengthByScale[grades.boulderingScale];
    if (scaleData == null) {
      return null;
    }

    // Get the realistic benchmark percentage for the user's bouldering grade
    final userBoulderingGrade = grades.boulderingGrade;
    final expectedPercentBodyweight = scaleData[userBoulderingGrade];

    if (expectedPercentBodyweight == null) {
      return null;
    }

    // Convert percentage of bodyweight to kg
    final expectedKg = (expectedPercentBodyweight / 100.0) * bodyWeightKg;
    return expectedKg;
  }

  Future<double?> _calculateSportExpectedStrength({
    required ClimbingGrades grades,
    required double bodyWeightKg,
  }) async {
    final strengthByScale =
        await _fingerStrengthLookupService.loadSportClimbingStrengthData();

    // Use the user's preferred sport climbing scale
    final scaleData = strengthByScale[grades.sportScale];
    if (scaleData == null) {
      return null;
    }

    // Get the realistic benchmark percentage for the user's sport grade
    final userSportGrade = grades.sportGrade;
    final expectedPercentBodyweight = scaleData[userSportGrade];

    if (expectedPercentBodyweight == null) {
      return null;
    }

    // Convert percentage of bodyweight to kg
    final expectedKg = (expectedPercentBodyweight / 100.0) * bodyWeightKg;
    return expectedKg;
  }
}
