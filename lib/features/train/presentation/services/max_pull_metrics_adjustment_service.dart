import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/defaults.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';

class MaxPullMetricsAdjustmentService {
  final WidgetRef ref;

  MaxPullMetricsAdjustmentService(this.ref);

  /// The weight [delta] kg from [currentWeight], kept in range.
  ///
  /// Only the page's shown value changes: the profile weight is written once,
  /// when the session is saved, so Discard leaves the profile untouched.
  double adjustWeight({
    required double currentWeight,
    required int delta,
  }) =>
      (currentWeight + delta)
          .clamp(AppDefaults.minWeightKg, AppDefaults.maxWeightKg)
          .toDouble();

  String? adjustBoulderingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String? currentScale,
    required String? currentGrade,
    required int delta,
  }) {
    if (currentScale == null || currentGrade == null) return null;

    final service = ref.read(climbingGradeSessionServiceProvider);
    // Shown only: the grade is written with the session on Save
    return service.adjustBoulderingGrade(
      gradeData: gradeData,
      currentScale: currentScale,
      currentGrade: currentGrade,
      delta: delta,
    );
  }

  String? adjustSportClimbingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String? currentScale,
    required String? currentGrade,
    required int delta,
  }) {
    if (currentScale == null || currentGrade == null) return null;

    final service = ref.read(climbingGradeSessionServiceProvider);
    return service.adjustSportClimbingGrade(
      gradeData: gradeData,
      currentScale: currentScale,
      currentGrade: currentGrade,
      delta: delta,
    );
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
