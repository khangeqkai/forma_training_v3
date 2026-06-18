import 'package:flutter/foundation.dart';
import 'rfd_calculator_service.dart';
import 'sustainable_force_calculator_service.dart';
import 'sustain_duration_calculator_service.dart';

/// Pull classification types based on dual-feature interpretation
/// RFD (explosiveness) + Sustain Duration (endurance near peak)
enum PullClassification {
  explosive,        // High RFD, short sustain - explosive power
  sustainable,      // Low RFD, long sustain - endurance/strength focus
  balanced,         // Medium RFD, medium sustain - balanced approach
  weak,             // Low RFD, short sustain - incomplete/aborted pull
  exceptional,      // High RFD, long sustain - rare combination of power and endurance
}

/// Result of pull classification with detailed reasoning
class PullClassificationResult {
  /// Primary classification type
  final PullClassification classification;

  /// Confidence score (0-1, where 1 is highly confident)
  final double confidence;

  /// Human-readable explanation of why this classification was chosen
  final String reason;

  /// RFD score (0-1, higher = more explosive)
  final double rfdScore;

  /// Sustain score (0-1, higher = more sustained near peak)
  final double sustainScore;

  const PullClassificationResult({
    required this.classification,
    required this.confidence,
    required this.reason,
    required this.rfdScore,
    required this.sustainScore,
  });

  /// Get classification label for display
  String get label {
    switch (classification) {
      case PullClassification.explosive:
        return 'Explosive';
      case PullClassification.sustainable:
        return 'Sustainable';
      case PullClassification.balanced:
        return 'Balanced';
      case PullClassification.weak:
        return 'Weak';
      case PullClassification.exceptional:
        return 'Exceptional';
    }
  }

  /// Get short label
  String get shortLabel {
    switch (classification) {
      case PullClassification.explosive:
        return 'Explosive';
      case PullClassification.sustainable:
        return 'Sustain';
      case PullClassification.balanced:
        return 'Balanced';
      case PullClassification.weak:
        return 'Weak';
      case PullClassification.exceptional:
        return 'Exceptional';
    }
  }

  /// Get emoji for classification
  String get emoji {
    switch (classification) {
      case PullClassification.explosive:
        return '⚡';
      case PullClassification.sustainable:
        return '🏋️';
      case PullClassification.balanced:
        return '⚖️';
      case PullClassification.weak:
        return '⚠️';
      case PullClassification.exceptional:
        return '🌟';
    }
  }
}

/// Service to classify pulls using dual-feature interpretation
///
/// Classification Rules (from biomechanics best practices):
/// - RFD high, sustain short  → Explosive
/// - RFD low, sustain long    → Sustainable
/// - RFD medium, sustain medium → Balanced
/// - RFD low, sustain short   → Weak / aborted
/// - RFD high, sustain long   → Exceptional (rare)
class PullClassificationService {
  /// Sustain duration thresholds (seconds above 90% of peak)
  static const double shortSustainThreshold = 0.3;
  static const double longSustainThreshold = 0.5;

  /// RFD slope thresholds (kg/s)
  static const double lowRfdThreshold = 800.0;
  static const double highRfdThreshold = 1500.0;

  /// Classify a pull based on RFD and sustain duration
  ///
  /// [rfdResult] - RFD analysis (backwards from peak)
  /// [sustainableResult] - Sustainable force analysis (not used for classification, but kept for compatibility)
  /// [sustainDurationResult] - Sustain duration above 90% of peak
  /// [holdTime] - Time above 80% (legacy, not used in new classification)
  /// [totalDuration] - Total pull duration
  ///
  /// Returns classification with confidence and reasoning
  static PullClassificationResult classify({
    required RfdResult? rfdResult,
    required SustainableForceResult? sustainableResult,
    required SustainDurationResult? sustainDurationResult,
    required double holdTime,
    required double totalDuration,
  }) {
    // Handle case where we don't have enough data
    if (rfdResult == null || sustainDurationResult == null) {
      return const PullClassificationResult(
        classification: PullClassification.weak,
        confidence: 0.0,
        reason: 'Insufficient data for classification',
        rfdScore: 0.0,
        sustainScore: 0.0,
      );
    }

    // Calculate normalized scores (0-1 scale)
    final rfdScore = _calculateRfdScore(rfdResult.rfdSlope);
    final sustainScore = _calculateSustainScore(sustainDurationResult.durationSeconds);

    debugPrint(
      '🎯 [Classification] RFD: ${rfdResult.rfdSlope.toStringAsFixed(0)} kg/s (score: ${rfdScore.toStringAsFixed(2)}), '
      'Sustain: ${sustainDurationResult.durationSeconds.toStringAsFixed(3)}s (score: ${sustainScore.toStringAsFixed(2)})',
    );

    // Classify based on dual-feature interpretation
    final classification = _determineClassification(
      rfdScore: rfdScore,
      sustainScore: sustainScore,
    );

    final reason = _buildReason(
      classification: classification,
      rfdSlope: rfdResult.rfdSlope,
      rfdWindow: rfdResult.windowDuration,
      sustainDuration: sustainDurationResult.durationSeconds,
    );

    final confidence = _calculateConfidence(
      rfdScore: rfdScore,
      sustainScore: sustainScore,
      classification: classification,
    );

    return PullClassificationResult(
      classification: classification,
      confidence: confidence,
      reason: reason,
      rfdScore: rfdScore,
      sustainScore: sustainScore,
    );
  }

  /// Calculate RFD score (0-1 scale)
  /// Based on slope in kg/s: <800=low, >1500=high
  static double _calculateRfdScore(double rfdSlope) {
    if (rfdSlope < lowRfdThreshold) {
      return 0.0;
    } else if (rfdSlope > highRfdThreshold) {
      return 1.0;
    } else {
      return (rfdSlope - lowRfdThreshold) / (highRfdThreshold - lowRfdThreshold);
    }
  }

  /// Calculate sustain score (0-1 scale)
  /// Based on duration above 90% of peak: <0.3s=short, >0.5s=long
  static double _calculateSustainScore(double sustainDuration) {
    if (sustainDuration < shortSustainThreshold) {
      return 0.0;
    } else if (sustainDuration > longSustainThreshold) {
      return 1.0;
    } else {
      return (sustainDuration - shortSustainThreshold) /
             (longSustainThreshold - shortSustainThreshold);
    }
  }

  /// Determine classification based on RFD and sustain scores
  static PullClassification _determineClassification({
    required double rfdScore,
    required double sustainScore,
  }) {
    // Define boundaries
    const highThreshold = 0.7;
    const lowThreshold = 0.3;

    final isRfdHigh = rfdScore >= highThreshold;
    final isRfdLow = rfdScore <= lowThreshold;
    final isRfdMedium = !isRfdHigh && !isRfdLow;

    final isSustainLong = sustainScore >= highThreshold;
    final isSustainShort = sustainScore <= lowThreshold;
    final isSustainMedium = !isSustainLong && !isSustainShort;

    // Apply classification rules
    if (isRfdHigh && isSustainLong) {
      return PullClassification.exceptional; // Rare: both explosive and sustained
    } else if (isRfdHigh && (isSustainShort || isSustainMedium)) {
      return PullClassification.explosive; // Fast rise, short hold
    } else if (isRfdLow && isSustainLong) {
      return PullClassification.sustainable; // Slow rise, long hold
    } else if (isRfdLow && isSustainShort) {
      return PullClassification.weak; // Slow rise, short hold = incomplete
    } else if (isRfdMedium || isSustainMedium) {
      return PullClassification.balanced; // Everything else is balanced
    } else {
      // Fallback for edge cases
      return PullClassification.balanced;
    }
  }

  /// Build human-readable reason for classification
  static String _buildReason({
    required PullClassification classification,
    required double rfdSlope,
    required double rfdWindow,
    required double sustainDuration,
  }) {
    final rfdStr = '${rfdSlope.toStringAsFixed(0)} kg/s RFD';
    final windowStr = '${rfdWindow.toStringAsFixed(2)}s window';
    final sustainStr = '${sustainDuration.toStringAsFixed(2)}s above 90%';

    switch (classification) {
      case PullClassification.explosive:
        return 'Explosive: $rfdStr ($windowStr), short sustain ($sustainStr)';
      case PullClassification.sustainable:
        return 'Sustainable: Low RFD ($rfdStr), long sustain ($sustainStr)';
      case PullClassification.balanced:
        return 'Balanced: $rfdStr ($windowStr), medium sustain ($sustainStr)';
      case PullClassification.weak:
        return 'Weak: Low RFD ($rfdStr), short sustain ($sustainStr) - possibly aborted';
      case PullClassification.exceptional:
        return 'Exceptional: High RFD ($rfdStr) + long sustain ($sustainStr) - rare!';
    }
  }

  /// Calculate confidence based on how clearly the pull fits the classification
  static double _calculateConfidence({
    required double rfdScore,
    required double sustainScore,
    required PullClassification classification,
  }) {
    // For exceptional and weak, we want clear separation
    if (classification == PullClassification.exceptional) {
      // Both should be high
      return ((rfdScore + sustainScore) / 2).clamp(0.5, 1.0);
    } else if (classification == PullClassification.weak) {
      // Both should be low
      final lowness = 1.0 - ((rfdScore + sustainScore) / 2);
      return lowness.clamp(0.5, 1.0);
    } else if (classification == PullClassification.explosive) {
      // High RFD, low-medium sustain
      return rfdScore.clamp(0.5, 1.0);
    } else if (classification == PullClassification.sustainable) {
      // Low RFD, high sustain
      return sustainScore.clamp(0.5, 1.0);
    } else {
      // Balanced - confidence based on how centered it is
      final centeredness = 1.0 - ((rfdScore - 0.5).abs() + (sustainScore - 0.5).abs()) / 2;
      return centeredness.clamp(0.5, 0.8);
    }
  }
}
