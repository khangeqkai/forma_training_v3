import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';
import '../entities/pull_entity.dart';
import 'sustainable_force_calculator_service.dart';
import 'rfd_calculator_service.dart';
import 'pull_classification_service.dart';
import 'sustain_duration_calculator_service.dart';
import 'contact_strength_calculator_service.dart';

/// Service to detect and extract individual pulls from temporal force data
///
/// Pull Detection Logic:
/// - A pull starts when force exceeds 5kg threshold
/// - A pull ends when force drops below 5kg threshold
/// - Each pull is a continuous segment between these thresholds
/// - Zeros in temporal data are ignored (create natural gaps)
class PullDetectionService {
  /// Threshold for pull detection (in kg)
  static const double pullThreshold = 5.0;

  /// Detect all individual pulls from temporal force data
  /// Returns a list of PullEntity objects, each representing one detected pull
  static List<PullEntity> detectPulls(List<TemporalForceData> temporalData) {
    if (temporalData.isEmpty) {
      return [];
    }

    final pulls = <PullEntity>[];
    List<TemporalForceData> currentPullData = [];
    HandSelection? currentHand;
    double? pullStartTimestamp;
    int pullNumber = 0;

    for (final dataPoint in temporalData) {
      final force = dataPoint.force;

      // Check if force exceeds threshold (start or continue pull)
      if (force >= pullThreshold) {
        // Check if hand changed (shouldn't happen in valid data, but handle it)
        if (currentHand != null && currentHand != dataPoint.hand) {
          // Hand changed mid-pull - end current pull and start new one
          if (currentPullData.isNotEmpty) {
            final pull = _createPullEntity(
              currentPullData,
              currentHand,
              pullStartTimestamp!,
              ++pullNumber,
            );
            if (pull != null) {
              pulls.add(pull);
            }
          }
          // Start new pull with new hand
          currentPullData = [dataPoint];
          currentHand = dataPoint.hand;
          pullStartTimestamp = dataPoint.timestampMs;
        } else {
          // Continue current pull or start new one
          if (currentPullData.isEmpty) {
            pullStartTimestamp = dataPoint.timestampMs;
          }
          currentPullData.add(dataPoint);
          currentHand = dataPoint.hand;
        }
      } else {
        // Force below threshold - end current pull if one is active
        if (currentPullData.isNotEmpty && currentHand != null) {
          final pull = _createPullEntity(
            currentPullData,
            currentHand,
            pullStartTimestamp!,
            ++pullNumber,
          );
          if (pull != null) {
            pulls.add(pull);
          }
          // Reset for next pull
          currentPullData = [];
          currentHand = null;
          pullStartTimestamp = null;
        }
      }
    }

    // Handle any remaining pull at the end of session
    if (currentPullData.isNotEmpty && currentHand != null) {
      final pull = _createPullEntity(
        currentPullData,
        currentHand,
        pullStartTimestamp!,
        ++pullNumber,
      );
      if (pull != null) {
        pulls.add(pull);
      }
    }

    debugPrint('🎯 [PullDetection] Detected ${pulls.length} pulls from ${temporalData.length} data points');
    for (final pull in pulls) {
      debugPrint('   Pull #${pull.pullNumber}: ${pull.handLabel} hand, ${pull.maxForce.toStringAsFixed(1)}kg max, ${pull.formattedDuration}');
    }

    return pulls;
  }

  /// Create a PullEntity from a collection of data points
  /// Returns null if the pull is invalid (empty or below threshold)
  static PullEntity? _createPullEntity(
    List<TemporalForceData> dataPoints,
    HandSelection hand,
    double startTimestamp,
    int pullNumber,
  ) {
    if (dataPoints.isEmpty) {
      return null;
    }

    // Calculate statistics
    final forces = dataPoints.map((d) => d.force).toList();
    final maxForce = forces.reduce((a, b) => a > b ? a : b);
    final avgForce = forces.reduce((a, b) => a + b) / forces.length;

    // Validate pull meets threshold
    if (maxForce < pullThreshold) {
      return null;
    }

    // Calculate timestamps
    final startTs = dataPoints.first.timestampMs;
    final endTs = dataPoints.last.timestampMs;
    final durationMs = endTs - startTs;

    // Calculate RFD metrics with default window
    final rfdResult = RfdCalculatorService.calculate(
      dataPoints: dataPoints,
      peakForce: maxForce,
      windowDurationMs: RfdCalculatorService.defaultWindow,
    );

    // Calculate hold time above 80% of peak
    final holdTime = RfdCalculatorService.calculateHoldTime(
      dataPoints: dataPoints,
      peakForce: maxForce,
      thresholdPercent: 0.8,
    );

    // Calculate sustainable force with default window (1 second)
    final sustainableResult = SustainableForceCalculatorService.calculate(
      dataPoints: dataPoints,
      windowDurationMs: SustainableForceCalculatorService.defaultWindow,
      peakForce: maxForce,
    );

    // Calculate sustain duration (time above 90% of peak)
    final sustainDurationResult = SustainDurationCalculatorService.calculate(
      dataPoints: dataPoints,
      peakForce: maxForce,
      thresholdPercent: 0.9,
    );

    // Calculate contact strength (early RFD at 100ms/200ms)
    final contactStrengthResult = ContactStrengthCalculatorService.calculate(
      dataPoints: dataPoints,
      peakForce: maxForce,
    );

    // Classify the pull
    final classificationResult = PullClassificationService.classify(
      rfdResult: rfdResult,
      sustainableResult: sustainableResult,
      sustainDurationResult: sustainDurationResult,
      holdTime: holdTime,
      totalDuration: durationMs / 1000.0,
    );

    return PullEntity(
      pullNumber: pullNumber,
      hand: hand,
      dataPoints: dataPoints,
      maxForce: maxForce,
      avgForce: avgForce,
      durationMs: durationMs,
      startTimestampMs: startTs,
      endTimestampMs: endTs,
      sustainableForceResult: sustainableResult,
      contactStrengthResult: contactStrengthResult,
      rfdResult: rfdResult,
      sustainDurationResult: sustainDurationResult,
      classificationResult: classificationResult,
      holdTime: holdTime,
    );
  }

  /// Get summary statistics for all detected pulls
  static Map<String, dynamic> getPullsSummary(List<PullEntity> pulls) {
    if (pulls.isEmpty) {
      return {
        'totalPulls': 0,
        'leftPulls': 0,
        'rightPulls': 0,
        'maxForce': 0.0,
        'avgMaxForce': 0.0,
      };
    }

    final leftPulls = pulls.where((p) => p.hand == HandSelection.left).toList();
    final rightPulls = pulls.where((p) => p.hand == HandSelection.right).toList();
    final allMaxForces = pulls.map((p) => p.maxForce).toList();
    final overallMaxForce = allMaxForces.reduce((a, b) => a > b ? a : b);
    final avgMaxForce = allMaxForces.reduce((a, b) => a + b) / allMaxForces.length;

    return {
      'totalPulls': pulls.length,
      'leftPulls': leftPulls.length,
      'rightPulls': rightPulls.length,
      'maxForce': overallMaxForce,
      'avgMaxForce': avgMaxForce,
      'leftMaxForce': leftPulls.isNotEmpty
          ? leftPulls.map((p) => p.maxForce).reduce((a, b) => a > b ? a : b)
          : 0.0,
      'rightMaxForce': rightPulls.isNotEmpty
          ? rightPulls.map((p) => p.maxForce).reduce((a, b) => a > b ? a : b)
          : 0.0,
    };
  }
}
