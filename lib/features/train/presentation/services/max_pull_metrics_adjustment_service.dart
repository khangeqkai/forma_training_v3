import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/defaults.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';

class MaxPullMetricsAdjustmentService {
  final WidgetRef ref;

  MaxPullMetricsAdjustmentService(this.ref);

  Future<double> adjustWeight({
    required double currentWeight,
    required int delta,
  }) async {
    final newWeight =
        (currentWeight + delta).clamp(AppDefaults.minWeightKg, AppDefaults.maxWeightKg);

    // Persist the change if a metrics row exists. updateClimbingMetrics records
    // failures in its own error state (it does not throw); surface that instead
    // of swallowing it silently.
    final user = ref.read(currentUserProvider);
    final metricsState = ref.read(climbingMetricsControllerProvider);

    if (user != null && metricsState.metrics != null) {
      await ref
          .read(climbingMetricsControllerProvider.notifier)
          .updateClimbingMetrics(
            currentMetrics: metricsState.metrics!,
            weight: newWeight,
            isWeightMetric: true,
          );
      final error = ref.read(climbingMetricsControllerProvider).error;
      if (error != null) {
        debugPrint('⚠️ [AdjustWeight] Failed to persist weight change: $error');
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

  ({
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade
  }) ensureDefaultGrades({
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
      sportClimbingScale:
          currentSportClimbingScale ?? defaults.sportClimbingScale,
      sportClimbingGrade:
          currentSportClimbingGrade ?? defaults.sportClimbingGrade,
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
