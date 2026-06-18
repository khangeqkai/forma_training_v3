import '../entities/pull_entity.dart';
import 'sustainable_force_calculator_service.dart';
import 'rfd_calculator_service.dart';
import 'pull_classification_service.dart';
import 'sustain_duration_calculator_service.dart';

/// Service to recalculate pull metrics with different analysis windows
class PullAnalysisService {
  /// Recalculate sustainable force, RFD, and classification for a pull with a new window size
  ///
  /// [pull] - The original pull entity
  /// [windowDurationMs] - New analysis window duration in milliseconds
  ///                       Use -1.0 for adaptive/auto window (finds natural rising phase)
  ///
  /// Returns a new PullEntity with recalculated metrics
  static PullEntity recalculateWithWindow({
    required PullEntity pull,
    required double windowDurationMs,
  }) {
    // Determine window to use (adaptive or fixed)
    final effectiveWindowMs = windowDurationMs == -1.0
        ? SustainDurationCalculatorService.calculateAdaptiveRfdWindow(
            dataPoints: pull.dataPoints,
            peakForce: pull.maxForce,
            thresholdPercent: 0.7, // Start from 70% of peak
          )
        : windowDurationMs;

    // Recalculate sustainable force with effective window
    final newSustainableResult = SustainableForceCalculatorService.calculate(
      dataPoints: pull.dataPoints,
      windowDurationMs: effectiveWindowMs,
      peakForce: pull.maxForce,
    );

    // Recalculate RFD with effective window (backwards from peak)
    final newRfdResult = RfdCalculatorService.calculate(
      dataPoints: pull.dataPoints,
      peakForce: pull.maxForce,
      windowDurationMs: effectiveWindowMs,
    );

    // Recalculate sustain duration (time above 90% of peak) - doesn't change with window
    // But we need to pass it to classification
    final sustainDurationResult = pull.sustainDurationResult ??
      SustainDurationCalculatorService.calculate(
        dataPoints: pull.dataPoints,
        peakForce: pull.maxForce,
        thresholdPercent: 0.9,
      );

    // Reclassify with new metrics
    final newClassificationResult = PullClassificationService.classify(
      rfdResult: newRfdResult,
      sustainableResult: newSustainableResult,
      sustainDurationResult: sustainDurationResult,
      holdTime: pull.holdTime ?? 0.0,
      totalDuration: pull.durationMs / 1000.0,
    );

    // Return updated pull entity
    return pull.copyWith(
      sustainableForceResult: newSustainableResult,
      rfdResult: newRfdResult,
      sustainDurationResult: sustainDurationResult,
      classificationResult: newClassificationResult,
    );
  }

  /// Recalculate all pulls in a list with a new window size
  static List<PullEntity> recalculateAllWithWindow({
    required List<PullEntity> pulls,
    required double windowDurationMs,
  }) {
    return pulls.map((pull) {
      return recalculateWithWindow(
        pull: pull,
        windowDurationMs: windowDurationMs,
      );
    }).toList();
  }
}
