import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';

/// Result of sustainable force analysis containing the best window and its metrics
class SustainableForceResult {
  /// Start index of the best sustainable window in the data points
  final int startIndex;

  /// End index of the best sustainable window in the data points
  final int endIndex;

  /// Average force during the sustainable window (kg)
  final double averageForce;

  /// Standard deviation of force during the window (stability measure)
  final double standardDeviation;

  /// Ratio of sustainable average to peak force (0-1)
  final double sustainRatio;

  /// Duration of the window in milliseconds
  final double windowDurationMs;

  const SustainableForceResult({
    required this.startIndex,
    required this.endIndex,
    required this.averageForce,
    required this.standardDeviation,
    required this.sustainRatio,
    required this.windowDurationMs,
  });
}

/// Service to calculate sustainable force within a pull
/// Finds the N-second window with the highest average force
class SustainableForceCalculatorService {
  /// Calculate sustainable force for a given time window
  ///
  /// [dataPoints] - Force data points from a single pull
  /// [windowDurationMs] - Analysis window duration in milliseconds (e.g., 1000ms = 1s)
  ///                       Use -1.0 for Auto mode (50% of pull duration)
  /// [peakForce] - Peak force of the pull for ratio calculation
  ///
  /// Returns the best sustainable window with metrics, or null if insufficient data
  static SustainableForceResult? calculate({
    required List<TemporalForceData> dataPoints,
    required double windowDurationMs,
    required double peakForce,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return null;
    }

    // Need at least some data points to analyze
    if (dataPoints.length < 3) {
      return null;
    }

    // Handle Auto mode (-1.0): use 50% of pull duration
    double effectiveWindowMs = windowDurationMs;
    if (windowDurationMs == -1.0) {
      final pullDuration = dataPoints.last.timestampMs - dataPoints.first.timestampMs;
      effectiveWindowMs = pullDuration * 0.5; // Auto = 50% of pull duration
      debugPrint('📊 [SustainableForce] Auto mode: using ${(effectiveWindowMs / 1000).toStringAsFixed(1)}s (50% of ${(pullDuration / 1000).toStringAsFixed(1)}s pull)');
    }

    // Calculate approximate sampling rate from first few points
    final samplingInterval = dataPoints.length > 1
        ? (dataPoints[1].timestampMs - dataPoints[0].timestampMs)
        : 10.0; // Default 10ms (100Hz)

    // Calculate how many samples we need for the window
    final samplesPerWindow = (effectiveWindowMs / samplingInterval).ceil();

    // If window is larger than available data, use all data
    if (samplesPerWindow >= dataPoints.length) {
      return _calculateWindowMetrics(
        dataPoints: dataPoints,
        startIndex: 0,
        endIndex: dataPoints.length - 1,
        peakForce: peakForce,
      );
    }

    // Sliding window approach: find the window with highest average
    double bestAverage = 0.0;
    int bestStartIndex = 0;

    for (int i = 0; i <= dataPoints.length - samplesPerWindow; i++) {
      final windowEnd = i + samplesPerWindow - 1;
      final windowPoints = dataPoints.sublist(i, windowEnd + 1);

      final windowAverage = windowPoints
          .map((p) => p.force)
          .reduce((a, b) => a + b) / windowPoints.length;

      if (windowAverage > bestAverage) {
        bestAverage = windowAverage;
        bestStartIndex = i;
      }
    }

    final bestEndIndex = (bestStartIndex + samplesPerWindow - 1)
        .clamp(0, dataPoints.length - 1);

    return _calculateWindowMetrics(
      dataPoints: dataPoints,
      startIndex: bestStartIndex,
      endIndex: bestEndIndex,
      peakForce: peakForce,
    );
  }

  /// Calculate comprehensive metrics for a specific window
  static SustainableForceResult _calculateWindowMetrics({
    required List<TemporalForceData> dataPoints,
    required int startIndex,
    required int endIndex,
    required double peakForce,
  }) {
    final windowPoints = dataPoints.sublist(
      startIndex,
      (endIndex + 1).clamp(0, dataPoints.length),
    );

    if (windowPoints.isEmpty) {
      throw Exception('Window points cannot be empty');
    }

    // Calculate average force
    final forces = windowPoints.map((p) => p.force).toList();
    final averageForce = forces.reduce((a, b) => a + b) / forces.length;

    // Calculate standard deviation (stability)
    final variance = forces
        .map((f) => (f - averageForce) * (f - averageForce))
        .reduce((a, b) => a + b) / forces.length;
    final standardDeviation = variance > 0 ? variance : 0.0;

    // Calculate sustain ratio
    final sustainRatio = peakForce > 0 ? (averageForce / peakForce) : 0.0;

    // Calculate actual window duration
    final windowDurationMs = windowPoints.length > 1
        ? windowPoints.last.timestampMs - windowPoints.first.timestampMs
        : 0.0;

    debugPrint(
      '📊 [SustainableForce] Window [$startIndex-$endIndex]: '
      'Avg=${averageForce.toStringAsFixed(1)}kg, '
      'Ratio=${(sustainRatio * 100).toStringAsFixed(0)}%, '
      'StdDev=${standardDeviation.toStringAsFixed(2)}kg, '
      'Duration=${windowDurationMs.toStringAsFixed(0)}ms',
    );

    return SustainableForceResult(
      startIndex: startIndex,
      endIndex: endIndex,
      averageForce: averageForce,
      standardDeviation: standardDeviation,
      sustainRatio: sustainRatio,
      windowDurationMs: windowDurationMs,
    );
  }

  /// Get available analysis window durations in milliseconds
  static List<double> get availableWindows => [
    500,   // 0.5 seconds
    1000,  // 1.0 seconds (default)
    1500,  // 1.5 seconds
    2000,  // 2.0 seconds
  ];

  /// Get default analysis window duration
  static double get defaultWindow => 1000.0; // 1 second
}
