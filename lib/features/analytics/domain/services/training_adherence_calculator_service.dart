import '../entities/training_breakdown_analytics_entity.dart';

/// Service for calculating target adherence metrics
class TrainingAdherenceCalculatorService {
  /// Calculate overall adherence percentage for the session
  ///
  /// Adherence = (sum of time above target) / (sum of actual rep durations) * 100
  double calculateOverallAdherence(List<TrainingBreakdownAnalyticsEntity> breakdowns) {
    final workReps = breakdowns.where((b) => b.isWorkRep).toList();

    if (workReps.isEmpty) return 0.0;

    final totalTimeAboveTarget = workReps
        .map((b) => b.timeAboveTargetSeconds)
        .reduce((a, b) => a + b);

    final totalDuration = workReps
        .map((b) => b.actualDurationSeconds)
        .reduce((a, b) => a + b);

    if (totalDuration == 0) return 0.0;

    return (totalTimeAboveTarget / totalDuration) * 100;
  }

  /// Calculate adherence percentage for a specific rep
  double calculateRepAdherence(TrainingBreakdownAnalyticsEntity breakdown) {
    if (!breakdown.isWorkRep || breakdown.actualDurationSeconds == 0) {
      return 0.0;
    }

    return (breakdown.timeAboveTargetSeconds / breakdown.actualDurationSeconds) * 100;
  }

  /// Calculate average adherence for a specific set
  double calculateSetAdherence(List<TrainingBreakdownAnalyticsEntity> setBreakdowns) {
    final workReps = setBreakdowns.where((b) => b.isWorkRep).toList();

    if (workReps.isEmpty) return 0.0;

    final adherences = workReps.map((b) => calculateRepAdherence(b)).toList();
    return adherences.reduce((a, b) => a + b) / adherences.length;
  }

  /// Get adherence rating color
  /// Green (≥95%), Orange (≥85%), Red (<85%)
  AdherenceRating getAdherenceRating(double adherencePct) {
    if (adherencePct >= 95) {
      return AdherenceRating.excellent;
    } else if (adherencePct >= 85) {
      return AdherenceRating.good;
    } else if (adherencePct >= 75) {
      return AdherenceRating.moderate;
    } else {
      return AdherenceRating.poor;
    }
  }

  /// Get adherence rating text
  String getAdherenceRatingText(AdherenceRating rating) {
    switch (rating) {
      case AdherenceRating.excellent:
        return 'Excellent';
      case AdherenceRating.good:
        return 'Good';
      case AdherenceRating.moderate:
        return 'Moderate';
      case AdherenceRating.poor:
        return 'Needs Work';
    }
  }

  /// Get adherence icon
  String getAdherenceIcon(AdherenceRating rating) {
    switch (rating) {
      case AdherenceRating.excellent:
        return '🎯';
      case AdherenceRating.good:
        return '✅';
      case AdherenceRating.moderate:
        return '⚠️';
      case AdherenceRating.poor:
        return '❌';
    }
  }

  /// Calculate average actual force from breakdowns
  double calculateAverageActualForce(List<TrainingBreakdownAnalyticsEntity> breakdowns) {
    final workReps = breakdowns
        .where((b) => b.isWorkRep && b.actualAvgForce != null)
        .toList();

    if (workReps.isEmpty) return 0.0;

    final totalActual = workReps.map((b) => b.actualAvgForce!).reduce((a, b) => a + b);
    return totalActual / workReps.length;
  }

  /// Calculate maximum actual force achieved in session
  double calculateMaximumActualForce(List<TrainingBreakdownAnalyticsEntity> breakdowns) {
    final workReps = breakdowns
        .where((b) => b.isWorkRep && b.actualMaxForce != null)
        .toList();

    if (workReps.isEmpty) return 0.0;

    return workReps.map((b) => b.actualMaxForce!).reduce((a, b) => a > b ? a : b);
  }

  /// Find best rep (highest adherence)
  TrainingBreakdownAnalyticsEntity? findBestRep(
    List<TrainingBreakdownAnalyticsEntity> breakdowns,
  ) {
    final workReps = breakdowns.where((b) => b.isWorkRep && b.isSuccess).toList();

    if (workReps.isEmpty) return null;

    TrainingBreakdownAnalyticsEntity? bestRep;
    double bestAdherence = 0.0;

    for (final rep in workReps) {
      final adherence = calculateRepAdherence(rep);
      if (adherence > bestAdherence) {
        bestAdherence = adherence;
        bestRep = rep;
      }
    }

    return bestRep;
  }

  /// Find most challenging rep (lowest adherence, excluding skipped)
  TrainingBreakdownAnalyticsEntity? findMostChallengingRep(
    List<TrainingBreakdownAnalyticsEntity> breakdowns,
  ) {
    final workReps = breakdowns
        .where((b) => b.isWorkRep && !b.isSkipped)
        .toList();

    if (workReps.isEmpty) return null;

    TrainingBreakdownAnalyticsEntity? worstRep;
    double worstAdherence = 100.0;

    for (final rep in workReps) {
      final adherence = calculateRepAdherence(rep);
      if (adherence < worstAdherence) {
        worstAdherence = adherence;
        worstRep = rep;
      }
    }

    return worstRep;
  }
}

/// Adherence rating categories
enum AdherenceRating {
  excellent, // ≥95%
  good,      // ≥85%
  moderate,  // ≥75%
  poor,      // <75%
}
