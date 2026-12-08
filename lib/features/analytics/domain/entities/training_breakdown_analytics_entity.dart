import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';

part 'training_breakdown_analytics_entity.freezed.dart';

/// Entity for training breakdown (per-rep) analytics display
/// Maps data from training_breakdown table
@freezed
class TrainingBreakdownAnalyticsEntity with _$TrainingBreakdownAnalyticsEntity {
  const TrainingBreakdownAnalyticsEntity._();

  const factory TrainingBreakdownAnalyticsEntity({
    required String id,
    required String userId,
    required String sessionId,
    required int setIndex,
    required int repIndex,
    required String repType, // 'work' or 'rest'
    required double actualDurationSeconds,
    double? actualMaxForce, // NULL for rest reps
    double? actualAvgForce, // NULL for rest reps
    required double timeAboveTargetSeconds,
    required String repOutcome, // work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
    Uint8List? temporalBlobData, // empty/null for rest reps
    /// True when the rep holds a force recording that could not be read
    /// (its stored text is not valid Base64). [temporalBlobData] is then
    /// null, but the rep did record force data.
    @Default(false) bool temporalBlobUnreadable,
    required DateTime startedAt,
    required DateTime completedAt,
    required DateTime createdAt,
  }) = _TrainingBreakdownAnalyticsEntity;

  /// Check if this is a work rep (not rest)
  bool get isWorkRep => repType == 'work';

  /// Check if this is a rest rep
  bool get isRestRep => repType == 'rest';

  /// Check if rep was successful
  bool get isSuccess => repOutcome == 'success' || repOutcome == 'completed';

  /// Check if rep was failed
  bool get isFailed => repOutcome.contains('failed');

  /// Check if rep was skipped
  bool get isSkipped => repOutcome == 'skipped';

  /// Get formatted duration (e.g., "10.5s")
  String get formattedDuration {
    return '${actualDurationSeconds.toStringAsFixed(1)}s';
  }

  /// Get formatted max force (e.g., "42.1kg" or "-")
  String get formattedMaxForce {
    if (actualMaxForce == null) return '-';
    return '${actualMaxForce!.toStringAsFixed(1)}kg';
  }

  /// Get formatted avg force (e.g., "38.5kg" or "-")
  String get formattedAvgForce {
    if (actualAvgForce == null) return '-';
    return '${actualAvgForce!.toStringAsFixed(1)}kg';
  }

  /// Get formatted time above target (e.g., "8.5s")
  String get formattedTimeAboveTarget {
    return '${timeAboveTargetSeconds.toStringAsFixed(1)}s';
  }

  /// Calculate percentage above/below target force
  /// Returns null if not applicable (rest rep or no target)
  double? calculateTargetPercentage(double? targetForce) {
    if (targetForce == null || actualAvgForce == null) return null;
    if (targetForce == 0) return null;
    return ((actualAvgForce! / targetForce) * 100) - 100;
  }

  /// Get rep outcome display icon
  String get outcomeIcon {
    if (isSuccess) return '✅';
    if (isFailed) return '❌';
    if (isSkipped) return '⏭️';
    return '⚠️';
  }

  /// Get rep outcome display text
  String get outcomeText {
    switch (repOutcome) {
      case 'success':
        return 'Success';
      case 'completed':
        return 'Completed';
      case 'failed_low_force':
        return 'Failed (Low Force)';
      case 'skipped':
        return 'Skipped';
      default:
        return 'Unknown';
    }
  }
}
