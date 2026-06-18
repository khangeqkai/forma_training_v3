import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';

/// Result of Rate of Force Development (RFD) analysis
class RfdResult {
  /// Time duration of the RFD window analyzed (seconds)
  final double windowDuration;

  /// Average slope during the window before peak (N/s or kg/s)
  final double rfdSlope;

  /// Force at start of RFD window
  final double startForce;

  /// Peak force value
  final double peakForce;

  /// Start index of RFD window in data points
  final int startIndex;

  /// Peak index in data points
  final int peakIndex;

  /// Actual window duration used (may be less than requested if data limited)
  final double actualWindowDurationMs;

  const RfdResult({
    required this.windowDuration,
    required this.rfdSlope,
    required this.startForce,
    required this.peakForce,
    required this.startIndex,
    required this.peakIndex,
    required this.actualWindowDurationMs,
  });

  /// Get RFD slope in kg/s (same as N/s numerically)
  double get rfdKgPerSecond => rfdSlope;

  /// Get force change in the window
  double get forceChange => peakForce - startForce;
}

/// Service to calculate Rate of Force Development (RFD)
/// Measures how fast force rises in a time window BEFORE the peak
class RfdCalculatorService {
  /// Minimum force change to consider significant (kg)
  static const double minForceChange = 5.0;

  /// Calculate RFD metrics for a pull with a selectable time window
  ///
  /// [dataPoints] - Force data points from a single pull
  /// [peakForce] - Maximum force achieved in the pull
  /// [windowDurationMs] - Time window to analyze backwards from peak (milliseconds)
  ///
  /// Returns RFD analysis result, or null if insufficient data
  static RfdResult? calculate({
    required List<TemporalForceData> dataPoints,
    required double peakForce,
    required double windowDurationMs,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return null;
    }

    if (dataPoints.length < 2) {
      return null; // Need at least 2 points for slope
    }

    // Find where peak occurs
    int peakIndex = -1;
    for (int i = dataPoints.length - 1; i >= 0; i--) {
      if (dataPoints[i].force >= peakForce * 0.999) {
        peakIndex = i;
        break;
      }
    }

    if (peakIndex == -1 || peakIndex == 0) {
      debugPrint('⚠️ [RFD] Peak not found or at start');
      return null;
    }

    // Calculate the target start time for RFD window (going backwards from peak)
    final peakTime = dataPoints[peakIndex].timestampMs;
    final targetStartTime = peakTime - windowDurationMs;

    // Find the actual start index (closest to target start time, but not beyond)
    int startIndex = 0;
    double actualStartTime = dataPoints.first.timestampMs;

    // Find the point closest to our target start time
    for (int i = peakIndex - 1; i >= 0; i--) {
      if (dataPoints[i].timestampMs <= targetStartTime) {
        startIndex = i;
        actualStartTime = dataPoints[i].timestampMs;
        break;
      }
    }

    // Edge case: if target start time is before first data point, use first point
    if (startIndex == 0) {
      actualStartTime = dataPoints.first.timestampMs;
    }

    // Calculate actual window duration used
    final actualWindowMs = peakTime - actualStartTime;
    final actualWindowSeconds = actualWindowMs / 1000.0;

    // Get forces at start and peak
    final startForce = dataPoints[startIndex].force;
    final forceChange = peakForce - startForce;

    // Check if force change is significant
    if (forceChange < minForceChange) {
      debugPrint('⚠️ [RFD] Force change too small in window: ${forceChange.toStringAsFixed(1)}kg');
      return null;
    }

    // Calculate RFD slope (force change / time)
    final rfdSlope = actualWindowSeconds > 0 ? (forceChange / actualWindowSeconds) : 0.0;

    debugPrint(
      '⚡ [RFD] Window: ${actualWindowSeconds.toStringAsFixed(3)}s '
      '(requested ${(windowDurationMs / 1000).toStringAsFixed(1)}s), '
      'Slope: ${rfdSlope.toStringAsFixed(1)} kg/s, '
      'ΔForce: ${forceChange.toStringAsFixed(1)}kg',
    );

    return RfdResult(
      windowDuration: actualWindowSeconds,
      rfdSlope: rfdSlope,
      startForce: startForce,
      peakForce: peakForce,
      startIndex: startIndex,
      peakIndex: peakIndex,
      actualWindowDurationMs: actualWindowMs,
    );
  }

  /// Classify RFD speed based on slope
  ///
  /// Returns 'Explosive', 'Fast', 'Moderate', or 'Slow'
  static String classifyRfdSpeed(double rfdSlope) {
    if (rfdSlope > 1500) {
      return 'Explosive';
    } else if (rfdSlope > 1000) {
      return 'Fast';
    } else if (rfdSlope > 500) {
      return 'Moderate';
    } else {
      return 'Slow';
    }
  }

  /// Calculate hold time above a percentage of peak force
  ///
  /// [dataPoints] - Force data points
  /// [peakForce] - Peak force value
  /// [thresholdPercent] - Percentage of peak (e.g., 0.8 for 80%)
  ///
  /// Returns duration in seconds
  static double calculateHoldTime({
    required List<TemporalForceData> dataPoints,
    required double peakForce,
    double thresholdPercent = 0.8,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return 0.0;
    }

    final threshold = peakForce * thresholdPercent;
    final pointsAboveThreshold = dataPoints.where((p) => p.force >= threshold).toList();

    if (pointsAboveThreshold.isEmpty) {
      return 0.0;
    }

    // Calculate duration from first to last point above threshold
    final startTime = pointsAboveThreshold.first.timestampMs;
    final endTime = pointsAboveThreshold.last.timestampMs;
    final durationMs = endTime - startTime;

    return durationMs / 1000.0; // Convert to seconds
  }

  /// Get available RFD analysis window durations (same as sustainable force windows)
  static List<double> get availableWindows => [
    500,   // 0.5 seconds
    1000,  // 1.0 seconds (default)
    1500,  // 1.5 seconds
    2000,  // 2.0 seconds
  ];

  /// Get default RFD analysis window duration
  static double get defaultWindow => 1000.0; // 1 second
}
