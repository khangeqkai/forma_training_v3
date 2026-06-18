import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';

/// Result of Contact Strength (Early RFD) analysis
/// Measures explosive force development in the first 100-200ms
class ContactStrengthResult {
  /// RFD at 100ms window (N/s or kg/s)
  final double rfdAt100ms;

  /// RFD at 200ms window (N/s or kg/s)
  final double rfdAt200ms;

  /// Force achieved at 100ms
  final double forceAt100ms;

  /// Force achieved at 200ms
  final double forceAt200ms;

  /// Index of data point closest to 100ms
  final int index100ms;

  /// Index of data point closest to 200ms
  final int index200ms;

  /// Peak force for context
  final double peakForce;

  const ContactStrengthResult({
    required this.rfdAt100ms,
    required this.rfdAt200ms,
    required this.forceAt100ms,
    required this.forceAt200ms,
    required this.index100ms,
    required this.index200ms,
    required this.peakForce,
  });

  /// Get research benchmark comparison for context
  /// Based on: PMC7997018 - Elite climbers: ~197 kg/s at 100ms
  /// Returns benchmark level without subjective classification
  String get researchBenchmark {
    if (rfdAt100ms < 109) {
      return 'Below intermediate';
    } else if (rfdAt100ms < 117) {
      return 'Intermediate';
    } else if (rfdAt100ms < 197) {
      return 'Advanced';
    } else {
      return 'Elite';
    }
  }

  /// Get percentage of force reached at 100ms
  double get percentAt100ms => peakForce > 0 ? (forceAt100ms / peakForce) * 100 : 0;

  /// Get percentage of force reached at 200ms
  double get percentAt200ms => peakForce > 0 ? (forceAt200ms / peakForce) * 100 : 0;
}

/// Service to calculate Contact Strength (Early RFD)
///
/// Contact strength measures how quickly force is generated in the first
/// 100-200ms of a pull, indicating explosive power capability.
///
/// Research basis: PMC7997018, Fuss et al. (2021)
/// - Elite climbers: ~197 kg/s at 100ms, ~216 kg/s at 200ms
/// - Advanced climbers: ~117 kg/s at 100ms, ~170 kg/s at 200ms
/// - Intermediate climbers: ~109 kg/s at 100ms, ~149 kg/s at 200ms
class ContactStrengthCalculatorService {
  /// Standard time windows for contact strength measurement
  static const double window100ms = 100.0;
  static const double window200ms = 200.0;

  /// Minimum force threshold to consider valid measurement (kg)
  static const double minForceThreshold = 5.0;

  /// Calculate contact strength (early RFD) for a pull
  ///
  /// Measures RFD from force onset (0kg) to 100ms and 200ms
  ///
  /// [dataPoints] - Force data points from a single pull
  /// [peakForce] - Maximum force achieved in the pull
  ///
  /// Returns contact strength analysis, or null if insufficient data
  static ContactStrengthResult? calculate({
    required List<TemporalForceData> dataPoints,
    required double peakForce,
  }) {
    if (dataPoints.isEmpty || peakForce <= 0) {
      return null;
    }

    if (dataPoints.length < 3) {
      return null; // Need at least a few points
    }

    // Find force onset - first point exceeding minimum threshold
    int onsetIndex = -1;
    double onsetTime = 0.0;

    for (int i = 0; i < dataPoints.length; i++) {
      if (dataPoints[i].force >= minForceThreshold) {
        onsetIndex = i;
        onsetTime = dataPoints[i].timestampMs;
        break;
      }
    }

    if (onsetIndex == -1) {
      debugPrint('⚠️ [ContactStrength] No force onset found above ${minForceThreshold}kg');
      return null;
    }

    // Find data point closest to 100ms after onset
    final target100ms = onsetTime + window100ms;
    int index100ms = -1;
    double force100ms = 0.0;

    for (int i = onsetIndex; i < dataPoints.length; i++) {
      if (dataPoints[i].timestampMs >= target100ms) {
        index100ms = i;
        force100ms = dataPoints[i].force;
        break;
      }
    }

    // If we don't reach 100ms, use last available point
    if (index100ms == -1) {
      index100ms = dataPoints.length - 1;
      force100ms = dataPoints[index100ms].force;
      debugPrint('⚠️ [ContactStrength] Pull shorter than 100ms, using end point');
    }

    // Find data point closest to 200ms after onset
    final target200ms = onsetTime + window200ms;
    int index200ms = -1;
    double force200ms = 0.0;

    for (int i = onsetIndex; i < dataPoints.length; i++) {
      if (dataPoints[i].timestampMs >= target200ms) {
        index200ms = i;
        force200ms = dataPoints[i].force;
        break;
      }
    }

    // If we don't reach 200ms, use last available point
    if (index200ms == -1) {
      index200ms = dataPoints.length - 1;
      force200ms = dataPoints[index200ms].force;
      debugPrint('⚠️ [ContactStrength] Pull shorter than 200ms, using end point');
    }

    // Use the values directly since they're now non-nullable
    final safeIndex100ms = index100ms;
    final safeIndex200ms = index200ms;
    final safeForce100ms = force100ms;
    final safeForce200ms = force200ms;

    // Calculate actual time elapsed
    final actualTime100ms = dataPoints[safeIndex100ms].timestampMs - onsetTime;
    final actualTime200ms = dataPoints[safeIndex200ms].timestampMs - onsetTime;

    // Calculate RFD (force change / time in seconds)
    final rfdAt100ms = actualTime100ms > 0
        ? (safeForce100ms - minForceThreshold) / (actualTime100ms / 1000.0)
        : 0.0;

    final rfdAt200ms = actualTime200ms > 0
        ? (safeForce200ms - minForceThreshold) / (actualTime200ms / 1000.0)
        : 0.0;

    debugPrint(
      '💪 [ContactStrength] '
      'RFD@100ms: ${rfdAt100ms.toStringAsFixed(1)} kg/s (${safeForce100ms.toStringAsFixed(1)}kg), '
      'RFD@200ms: ${rfdAt200ms.toStringAsFixed(1)} kg/s (${safeForce200ms.toStringAsFixed(1)}kg)',
    );

    return ContactStrengthResult(
      rfdAt100ms: rfdAt100ms,
      rfdAt200ms: rfdAt200ms,
      forceAt100ms: safeForce100ms,
      forceAt200ms: safeForce200ms,
      index100ms: safeIndex100ms,
      index200ms: safeIndex200ms,
      peakForce: peakForce,
    );
  }

  /// Get comparison to research benchmarks
  /// Returns objective benchmark level based on climbing research
  static String getResearchBenchmark(double rfdAt100ms) {
    if (rfdAt100ms < 109) {
      return 'Below intermediate';
    } else if (rfdAt100ms < 117) {
      return 'Intermediate';
    } else if (rfdAt100ms < 197) {
      return 'Advanced';
    } else {
      return 'Elite';
    }
  }
}
