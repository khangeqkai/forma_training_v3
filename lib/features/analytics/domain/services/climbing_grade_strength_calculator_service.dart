import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../train/domain/services/finger_strength_lookup_service.dart';
import '../entities/expected_strength_result_entity.dart';

class ClimbingGradeStrengthCalculatorService {
  final FingerStrengthLookupService _fingerStrengthLookupService;

  ClimbingGradeStrengthCalculatorService(this._fingerStrengthLookupService);

  /// Calculates the expected finger strength in kg based on the user's highest climbing grade and body weight
  /// Returns the higher of bouldering or sport climbing expected strength if user has both grades
  Future<ExpectedStrengthResultEntity?> calculateExpectedStrengthWithGrade({
    required ClimbingMetricsEntity climbingMetrics,
    required double bodyWeightKg,
  }) async {
    try {
      double? boulderingExpectedKg;
      double? sportExpectedKg;


      // Calculate bouldering expected strength if user has bouldering grade
      if (climbingMetrics.hasBoulderingGrade) {
        boulderingExpectedKg = await _calculateBoulderingExpectedStrength(
          climbingMetrics: climbingMetrics,
          bodyWeightKg: bodyWeightKg,
        );
      }

      // Calculate sport climbing expected strength if user has sport grade
      if (climbingMetrics.hasSportClimbingGrade) {
        sportExpectedKg = await _calculateSportExpectedStrength(
          climbingMetrics: climbingMetrics,
          bodyWeightKg: bodyWeightKg,
        );
      }

      // Return dual grades with smart separation logic
      if (boulderingExpectedKg != null && sportExpectedKg != null) {
        // Always put the higher strength as primary, lower as secondary
        if (boulderingExpectedKg > sportExpectedKg) {
          return ExpectedStrengthResultEntity(
            strengthKg: boulderingExpectedKg,
            grade: climbingMetrics.boulderingGrade!,
            gradeType: 'bouldering',
            secondaryStrengthKg: sportExpectedKg,
            secondaryGrade: climbingMetrics.sportClimbingGrade!,
            secondaryGradeType: 'sport',
          );
        } else {
          return ExpectedStrengthResultEntity(
            strengthKg: sportExpectedKg,
            grade: climbingMetrics.sportClimbingGrade!,
            gradeType: 'sport',
            secondaryStrengthKg: boulderingExpectedKg,
            secondaryGrade: climbingMetrics.boulderingGrade!,
            secondaryGradeType: 'bouldering',
          );
        }
      } else if (boulderingExpectedKg != null) {
        return ExpectedStrengthResultEntity(
          strengthKg: boulderingExpectedKg,
          grade: climbingMetrics.boulderingGrade!,
          gradeType: 'bouldering',
        );
      } else if (sportExpectedKg != null) {
        return ExpectedStrengthResultEntity(
          strengthKg: sportExpectedKg,
          grade: climbingMetrics.sportClimbingGrade!,
          gradeType: 'sport',
        );
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Calculates the expected finger strength in kg based on the user's highest climbing grade and body weight
  /// Returns the higher of bouldering or sport climbing expected strength if user has both grades
  /// Legacy method for backward compatibility
  Future<double?> calculateExpectedStrengthKg({
    required ClimbingMetricsEntity climbingMetrics,
    required double bodyWeightKg,
  }) async {
    final result = await calculateExpectedStrengthWithGrade(
      climbingMetrics: climbingMetrics,
      bodyWeightKg: bodyWeightKg,
    );
    return result?.strengthKg;
  }

  Future<double?> _calculateBoulderingExpectedStrength({
    required ClimbingMetricsEntity climbingMetrics,
    required double bodyWeightKg,
  }) async {
    try {
      final strengthByScale = await _fingerStrengthLookupService.loadBoulderingStrengthData();
      
      // Use the user's selected bouldering scale, not hardcoded V-scale
      final scaleData = strengthByScale[climbingMetrics.boulderingScale];
      if (scaleData == null) {
        return null;
      }

      // Get the realistic benchmark percentage for the user's bouldering grade
      final userBoulderingGrade = climbingMetrics.boulderingGrade;
      final expectedPercentBodyweight = scaleData[userBoulderingGrade];

      if (expectedPercentBodyweight == null) {
        return null;
      }

      // Convert percentage of bodyweight to kg
      final expectedKg = (expectedPercentBodyweight / 100.0) * bodyWeightKg;
      return expectedKg;
    } catch (e) {
      return null;
    }
  }

  Future<double?> _calculateSportExpectedStrength({
    required ClimbingMetricsEntity climbingMetrics,
    required double bodyWeightKg,
  }) async {
    try {
      final strengthByScale = await _fingerStrengthLookupService.loadSportClimbingStrengthData();
      
      // Use the user's preferred sport climbing scale
      final scaleData = strengthByScale[climbingMetrics.sportClimbingScale];
      if (scaleData == null) {
        return null;
      }

      // Get the realistic benchmark percentage for the user's sport grade
      final userSportGrade = climbingMetrics.sportClimbingGrade;
      final expectedPercentBodyweight = scaleData[userSportGrade];

      if (expectedPercentBodyweight == null) {
        return null;
      }

      // Convert percentage of bodyweight to kg
      final expectedKg = (expectedPercentBodyweight / 100.0) * bodyWeightKg;
      return expectedKg;
    } catch (e) {
      return null;
    }
  }
}