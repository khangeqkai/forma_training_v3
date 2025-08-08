import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';

class MaxPullMetricsAdjustmentService {
  final WidgetRef ref;
  
  MaxPullMetricsAdjustmentService(this.ref);
  
  Future<double> adjustWeight({
    required double? currentWeight,
    required int delta,
  }) async {
    // If no current weight, start with a default weight (70kg)
    final baseWeight = currentWeight ?? 70.0;
    final newWeight = (baseWeight + delta).clamp(30.0, 200.0); // Reasonable weight limits
    
    // Update climbing metrics in database if they exist
    final user = ref.read(currentUserProvider);
    final metricsState = ref.read(climbingMetricsControllerProvider);
    
    if (user != null && metricsState.metrics != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
          currentMetrics: metricsState.metrics!,
          weight: newWeight,
          isWeightMetric: true,
        );
      } catch (e) {
        // Handle error silently in production
      }
    }
    
    return newWeight;
  }
  
  String? adjustBoulderingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String? currentScale,
    required String? currentGrade,
    required int delta,
  }) {
    if (currentScale == null || currentGrade == null) return null;

    final service = ref.read(climbingGradeSessionServiceProvider);
    final newGrade = service.adjustBoulderingGrade(
      gradeData: gradeData,
      currentScale: currentScale,
      currentGrade: currentGrade,
      delta: delta,
    );

    if (newGrade != null) {
      service.updateClimbingGradeInDatabase(
        boulderingGrade: newGrade,
        sportClimbingGrade: null,
        currentBoulderingGrade: currentGrade,
        currentSportClimbingGrade: null,
      );
    }
    
    return newGrade;
  }
  
  String? adjustSportClimbingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String? currentScale,
    required String? currentGrade,
    required int delta,
  }) {
    if (currentScale == null || currentGrade == null) return null;

    final service = ref.read(climbingGradeSessionServiceProvider);
    final newGrade = service.adjustSportClimbingGrade(
      gradeData: gradeData,
      currentScale: currentScale,
      currentGrade: currentGrade,
      delta: delta,
    );

    if (newGrade != null) {
      service.updateClimbingGradeInDatabase(
        boulderingGrade: null,
        sportClimbingGrade: newGrade,
        currentBoulderingGrade: null,
        currentSportClimbingGrade: currentGrade,
      );
    }
    
    return newGrade;
  }
  
  ({String? boulderingScale, String? boulderingGrade, String? sportClimbingScale, String? sportClimbingGrade}) 
      ensureDefaultGrades({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String? currentBoulderingScale,
    required String? currentBoulderingGrade,
    required String? currentSportClimbingScale,
    required String? currentSportClimbingGrade,
  }) {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final defaults = service.getDefaultGrades(gradeData);
    
    return (
      boulderingScale: currentBoulderingScale ?? defaults.boulderingScale,
      boulderingGrade: currentBoulderingGrade ?? defaults.boulderingGrade,
      sportClimbingScale: currentSportClimbingScale ?? defaults.sportClimbingScale,
      sportClimbingGrade: currentSportClimbingGrade ?? defaults.sportClimbingGrade,
    );
  }
  
  bool hasMetricsChanged({
    required ClimbingMetricsEntity currentMetrics,
    required double? weight,
    required String? boulderingScale,
    required String? boulderingGrade,
    required String? sportClimbingScale,
    required String? sportClimbingGrade,
  }) {
    return weight != currentMetrics.weightKg ||
           boulderingScale != currentMetrics.boulderingScale ||
           boulderingGrade != currentMetrics.boulderingGrade ||
           sportClimbingScale != currentMetrics.sportClimbingScale ||
           sportClimbingGrade != currentMetrics.sportClimbingGrade;
  }
}