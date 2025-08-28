import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Service for managing climbing grade logic in training sessions
class ClimbingGradeSessionService {
  final Ref ref;

  ClimbingGradeSessionService(this.ref);

  /// Load climbing grade data from repository
  Future<Map<ClimbingType, Map<String, List<String>>>> loadClimbingGradeData() async {
    try {
      final repository = ref.read(climbingGradeRepositoryProvider);
      return await repository.loadClimbingGrades();
    } catch (e) {
      return {};
    }
  }

  /// Get default grades for first-time users
  ClimbingGradeDefaults getDefaultGrades(Map<ClimbingType, Map<String, List<String>>> gradeData) {
    String? defaultBoulderingScale;
    String? defaultBoulderingGrade;
    String? defaultSportClimbingScale;
    String? defaultSportClimbingGrade;

    // Initialize bouldering grade if not set
    if (gradeData[const ClimbingType.bouldering()] != null) {
      final boulderingScales = gradeData[const ClimbingType.bouldering()]!;
      if (boulderingScales.isNotEmpty) {
        final firstScale = boulderingScales.keys.first;
        final firstGrade = boulderingScales[firstScale]?.first;
        if (firstGrade != null) {
          defaultBoulderingScale = firstScale;
          defaultBoulderingGrade = firstGrade;
        }
      }
    }

    // Initialize sport climbing grade if not set
    if (gradeData[const ClimbingType.sportClimbing()] != null) {
      final sportScales = gradeData[const ClimbingType.sportClimbing()]!;
      if (sportScales.isNotEmpty) {
        final firstScale = sportScales.keys.first;
        final firstGrade = sportScales[firstScale]?.first;
        if (firstGrade != null) {
          defaultSportClimbingScale = firstScale;
          defaultSportClimbingGrade = firstGrade;
        }
      }
    }

    return ClimbingGradeDefaults(
      boulderingScale: defaultBoulderingScale,
      boulderingGrade: defaultBoulderingGrade,
      sportClimbingScale: defaultSportClimbingScale,
      sportClimbingGrade: defaultSportClimbingGrade,
    );
  }

  /// Adjust bouldering grade by delta steps
  String? adjustBoulderingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String currentScale,
    required String currentGrade,
    required int delta,
  }) {
    debugPrint('🏔️ [GradeService] Adjusting bouldering grade:');
    debugPrint('  - Current scale: $currentScale');
    debugPrint('  - Current grade: $currentGrade');
    debugPrint('  - Delta: $delta');
    debugPrint('  - Grade data keys: ${gradeData.keys.toList()}');
    
    const boulderingType = ClimbingType.bouldering();
    final boulderingData = gradeData[boulderingType];
    debugPrint('  - Bouldering data exists: ${boulderingData != null}');
    
    if (boulderingData != null) {
      debugPrint('  - Available scales: ${boulderingData.keys.toList()}');
      final scaleGrades = boulderingData[currentScale];
      debugPrint('  - Scale grades for $currentScale: ${scaleGrades?.length ?? 0} grades');
      
      if (scaleGrades != null) {
        final currentIndex = scaleGrades.indexOf(currentGrade);
        debugPrint('  - Current grade index: $currentIndex (of ${scaleGrades.length})');
        
        if (currentIndex != -1) {
          final newIndex = (currentIndex + delta).clamp(0, scaleGrades.length - 1);
          final newGrade = scaleGrades[newIndex];
          debugPrint('  - New index: $newIndex, New grade: $newGrade');
          return newGrade;
        } else {
          debugPrint('  - ❌ Current grade "$currentGrade" not found in scale grades: $scaleGrades');
        }
      } else {
        debugPrint('  - ❌ Scale "$currentScale" not found');
      }
    } else {
      debugPrint('  - ❌ Bouldering data not found in grade data');
    }
    
    return null;
  }

  /// Adjust sport climbing grade by delta steps
  String? adjustSportClimbingGrade({
    required Map<ClimbingType, Map<String, List<String>>> gradeData,
    required String currentScale,
    required String currentGrade,
    required int delta,
  }) {
    final scaleGrades = gradeData[const ClimbingType.sportClimbing()]?[currentScale];
    if (scaleGrades == null) return null;

    final currentIndex = scaleGrades.indexOf(currentGrade);
    if (currentIndex == -1) return null;

    final newIndex = (currentIndex + delta).clamp(0, scaleGrades.length - 1);
    return scaleGrades[newIndex];
  }

  /// Update climbing grades in database
  Future<void> updateClimbingGradeInDatabase({
    String? boulderingGrade,
    String? sportClimbingGrade,
    required String? currentBoulderingGrade,
    required String? currentSportClimbingGrade,
  }) async {
    final user = ref.read(currentUserProvider);
    final metricsState = ref.read(climbingMetricsControllerProvider);
    
    if (user != null && metricsState.metrics != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
          currentMetrics: metricsState.metrics!,
          boulderingGrade: boulderingGrade ?? currentBoulderingGrade,
          sportClimbingGrade: sportClimbingGrade ?? currentSportClimbingGrade,
        );
      } catch (e) {
        // Handle error silently in production
      }
    }
  }
}

/// Data class for default climbing grades
class ClimbingGradeDefaults {
  final String? boulderingScale;
  final String? boulderingGrade;
  final String? sportClimbingScale;
  final String? sportClimbingGrade;

  const ClimbingGradeDefaults({
    this.boulderingScale,
    this.boulderingGrade,
    this.sportClimbingScale,
    this.sportClimbingGrade,
  });
}

/// Riverpod provider for climbing grade session service
final climbingGradeSessionServiceProvider = Provider<ClimbingGradeSessionService>((ref) {
  return ClimbingGradeSessionService(ref);
});