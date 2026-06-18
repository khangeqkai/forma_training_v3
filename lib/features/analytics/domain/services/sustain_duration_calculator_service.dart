import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';

/// Result of sustain duration analysis
class SustainDurationResult {
  /// Duration above threshold in seconds
  final double durationSeconds;

  /// Threshold percentage used (e.g., 0.9 for 90%)
  final double thresholdPercent;

  /// Absolute threshold force value
  final double thresholdForce;

  /// Peak force used for threshold calculation
  final double peakForce;

  /// Start index of sustained region
  final int startIndex;

  /// End index of sustained region
  final int endIndex;

  const SustainDurationResult({
    required this.durationSeconds,
    required this.thresholdPercent,
    required this.thresholdForce,
    required this.peakForce,
    required this.startIndex,
    required this.endIndex,
  });

  /// Get formatted duration with percentage context
  String get formattedWithThreshold {
    return '${durationSeconds.toStringAsFixed(2)}s above ${(thresholdPercent * 100).toInt()}% of peak';
  }
}

/// Service to calculate sustain duration above a threshold
/// This measures how long force stays near peak, which indicates
/// the "sustain" characteristic of a pull (endurance vs explosive)
class SustainDurationCalculatorService {
  /// Default threshold: 90% of peak force
  static const double defaultThresholdPercent = 0.9;

  /// Calculate sustain duration above a percentage of peak force
  ///
  /// [dataPoints] - Force data points from a single pull
  /// [peakForce] - Maximum force achieved in the pull
  /// [thresholdPercent] - Percentage of peak to use as threshold (0.9 = 90%)
  ///
  /// Returns sustain duration analysis, or null if insufficient data
  static SustainDurationResult? calculate({
    required List<TemporalForceData> dataPoints,
    required double peakForce,
    double thresholdPercent = defaultThresholdPercent,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return null;
    }

    if (dataPoints.length < 2) {
      return null;
    }

    final thresholdForce = peakForce * thresholdPercent;

    // Find all points above threshold
    final pointsAboveThreshold = <TemporalForceData>[];
    final indicesAboveThreshold = <int>[];

    for (int i = 0; i < dataPoints.length; i++) {
      if (dataPoints[i].force >= thresholdForce) {
        pointsAboveThreshold.add(dataPoints[i]);
        indicesAboveThreshold.add(i);
      }
    }

    if (pointsAboveThreshold.isEmpty) {
      debugPrint('⚠️ [Sustain] No points above ${thresholdPercent * 100}% threshold');
      return null;
    }

    // Calculate duration from first to last point above threshold
    final startTime = pointsAboveThreshold.first.timestampMs;
    final endTime = pointsAboveThreshold.last.timestampMs;
    final durationMs = endTime - startTime;
    final durationSeconds = durationMs / 1000.0;

    final result = SustainDurationResult(
      durationSeconds: durationSeconds,
      thresholdPercent: thresholdPercent,
      thresholdForce: thresholdForce,
      peakForce: peakForce,
      startIndex: indicesAboveThreshold.first,
      endIndex: indicesAboveThreshold.last,
    );

    debugPrint(
      '⏱️ [Sustain] Duration: ${durationSeconds.toStringAsFixed(3)}s '
      'above ${(thresholdPercent * 100).toInt()}% '
      '(${thresholdForce.toStringAsFixed(1)}kg)',
    );

    return result;
  }

  /// Calculate adaptive RFD window based on rising phase
  ///
  /// Finds where force drops below a percentage of peak (e.g., 70-80%)
  /// and returns that duration as the "natural" rising phase
  ///
  /// [dataPoints] - Force data points
  /// [peakForce] - Peak force value
  /// [thresholdPercent] - Lower bound percentage (e.g., 0.7 for 70%)
  ///
  /// Returns duration of rising phase in milliseconds
  static double calculateAdaptiveRfdWindow({
    required List<TemporalForceData> dataPoints,
    required double peakForce,
    double thresholdPercent = 0.7,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return 1000.0; // Default 1 second
    }

    if (dataPoints.length < 2) {
      return 1000.0;
    }

    final thresholdForce = peakForce * thresholdPercent;

    // Find peak index
    int peakIndex = -1;
    for (int i = dataPoints.length - 1; i >= 0; i--) {
      if (dataPoints[i].force >= peakForce * 0.999) {
        peakIndex = i;
        break;
      }
    }

    if (peakIndex == -1 || peakIndex == 0) {
      return 1000.0;
    }

    // Find where force first exceeds threshold (going backwards from peak)
    int thresholdIndex = 0;
    for (int i = peakIndex; i >= 0; i--) {
      if (dataPoints[i].force < thresholdForce) {
        thresholdIndex = i;
        break;
      }
    }

    // Calculate duration of rising phase
    final risingPhaseDurationMs =
      dataPoints[peakIndex].timestampMs - dataPoints[thresholdIndex].timestampMs;

    debugPrint(
      '📈 [Adaptive RFD] Rising phase: ${(risingPhaseDurationMs / 1000).toStringAsFixed(3)}s '
      'from ${thresholdForce.toStringAsFixed(1)}kg '
      '(${(thresholdPercent * 100).toInt()}%) to peak',
    );

    return risingPhaseDurationMs;
  }
}
