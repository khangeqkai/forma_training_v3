import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../train/domain/services/finger_strength_lookup_service.dart';

class ClimbingGradeStrengthCalculatorService {
  final FingerStrengthLookupService _fingerStrengthLookupService;

  ClimbingGradeStrengthCalculatorService(this._fingerStrengthLookupService);

  /// Calculates the expected finger strength in kg based on the user's highest climbing grade and body weight
  /// Returns the higher of bouldering or sport climbing expected strength if user has both grades
  Future<double?> calculateExpectedStrengthKg({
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

      // Return the higher of the two expected strengths, or null if neither available
      if (boulderingExpectedKg != null && sportExpectedKg != null) {
        return boulderingExpectedKg > sportExpectedKg ? boulderingExpectedKg : sportExpectedKg;
      } else if (boulderingExpectedKg != null) {
        return boulderingExpectedKg;
      } else if (sportExpectedKg != null) {
        return sportExpectedKg;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<double?> _calculateBoulderingExpectedStrength({
    required ClimbingMetricsEntity climbingMetrics,
    required double bodyWeightKg,
  }) async {
    try {
      final strengthByScale = await _fingerStrengthLookupService.loadBoulderingStrengthData();
      final vScaleData = strengthByScale['V-scale'];
      if (vScaleData == null) {
        return null;
      }

      // Get the realistic benchmark percentage for the user's V-grade
      final userVGrade = climbingMetrics.boulderingGrade;
      final expectedPercentBodyweight = vScaleData[userVGrade];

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