import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../../../climbing_metrics/domain/repositories/climbing_metrics_repository.dart';
import '../services/finger_strength_lookup_service.dart';

class MaxStrengthTargetResult {
  final double targetWeightKg;
  final double strengthPercentage;
  final String sourceGrade; // Which grade was used (bouldering or sport)
  
  const MaxStrengthTargetResult({
    required this.targetWeightKg,
    required this.strengthPercentage,
    required this.sourceGrade,
  });
}

class CalculateMaxStrengthTargetUsecase {
  final ClimbingMetricsRepository _climbingMetricsRepository;
  final FingerStrengthLookupService _fingerStrengthService;
  
  CalculateMaxStrengthTargetUsecase(
    this._climbingMetricsRepository,
    this._fingerStrengthService,
  );
  
  /// Calculates the optimal max strength training target based on user's climbing grades
  /// Returns the target weight in kg (85% of calculated max pull strength)
  Future<Either<Failure, MaxStrengthTargetResult?>> call(String userId) async {
    try {
      // Get user's climbing metrics
      final metricsResult = await _climbingMetricsRepository.getClimbingMetrics(userId);
      
      return await metricsResult.fold(
        (failure) async {
          // If metrics not found, return null (no target can be calculated)
          if (failure.code == 'climbing_metrics_not_found') {
            return const Right(null);
          }
          return Left(failure);
        },
        (metrics) async {
          // Calculate optimal strength percentage based on grades
          final strengthPercentage = await _fingerStrengthService.calculateOptimalEnduranceTarget(
            boulderingScale: metrics.boulderingScale,
            boulderingGrade: metrics.boulderingGrade,
            sportClimbingScale: metrics.sportClimbingScale,
            sportClimbingGrade: metrics.sportClimbingGrade,
          );
          
          if (strengthPercentage == null) {
            // No valid grades to calculate from
            return const Right(null);
          }
          
          // Calculate target weight based on user's body weight
          // Apply 85% for max strength training (85% of max pull strength)
          final targetWeightKg = (metrics.weightKg * strengthPercentage / 100) * 0.85;
          
          // Determine which grade was used
          final boulderingStrength = await _fingerStrengthService.getBoulderingStrengthPercentage(
            metrics.boulderingScale,
            metrics.boulderingGrade,
          );
          
          final sportStrength = await _fingerStrengthService.getSportClimbingStrengthPercentage(
            metrics.sportClimbingScale,
            metrics.sportClimbingGrade,
          );
          
          String sourceGrade = 'Unknown';
          if (boulderingStrength != null && sportStrength != null) {
            sourceGrade = boulderingStrength > sportStrength 
                ? '${metrics.boulderingGrade} (Bouldering)'
                : '${metrics.sportClimbingGrade} (Sport)';
          } else if (boulderingStrength != null) {
            sourceGrade = '${metrics.boulderingGrade} (Bouldering)';
          } else if (sportStrength != null) {
            sourceGrade = '${metrics.sportClimbingGrade} (Sport)';
          }
          
          return Right(MaxStrengthTargetResult(
            targetWeightKg: targetWeightKg.roundToDouble(), // Round to nearest kg
            strengthPercentage: strengthPercentage,
            sourceGrade: sourceGrade,
          ));
        },
      );
    } catch (e) {
      return Left(DatabaseFailure('Failed to calculate max strength target: ${e.toString()}', 'CALC_MAX_STRENGTH_TARGET_ERROR'));
    }
  }
}