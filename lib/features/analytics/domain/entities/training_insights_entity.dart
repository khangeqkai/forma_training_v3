import 'package:freezed_annotation/freezed_annotation.dart';
import 'training_breakdown_analytics_entity.dart';
import '../services/training_adherence_calculator_service.dart';

part 'training_insights_entity.freezed.dart';

/// Comprehensive insights for a training session
@freezed
class TrainingInsightsEntity with _$TrainingInsightsEntity {
  const TrainingInsightsEntity._();

  const factory TrainingInsightsEntity({
    // Adherence metrics
    required double overallAdherencePct, // % time in target zone
    required AdherenceRating adherenceRating,
    required double averageTargetForce,
    required double averageActualForce,
    required double maximumActualForce,

    // Best/Worst rep identification
    TrainingBreakdownAnalyticsEntity? bestRep,
    TrainingBreakdownAnalyticsEntity? mostChallengingRep,
  }) = _TrainingInsightsEntity;

  /// Get adherence display text
  String get adherenceDisplayText {
    final rating = _getAdherenceRatingText();
    return '$rating (${overallAdherencePct.toStringAsFixed(0)}%)';
  }

  String _getAdherenceRatingText() {
    switch (adherenceRating) {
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

  /// Get best rep display text
  String? get bestRepDisplayText {
    if (bestRep == null) return null;
    return 'Set ${bestRep!.setIndex}, Rep ${bestRep!.repIndex}';
  }

  /// Get challenging rep display text
  String? get challengingRepDisplayText {
    if (mostChallengingRep == null) return null;
    return 'Set ${mostChallengingRep!.setIndex}, Rep ${mostChallengingRep!.repIndex}';
  }
}
