import 'package:freezed_annotation/freezed_annotation.dart';
import '../models/temporal_force_data.dart';
import '../services/sustainable_force_calculator_service.dart';
import '../services/rfd_calculator_service.dart';
import '../services/pull_classification_service.dart';
import '../services/sustain_duration_calculator_service.dart';
import '../services/contact_strength_calculator_service.dart';

part 'pull_entity.freezed.dart';

/// Represents a single detected pull from temporal data with comprehensive analysis
/// A pull is identified as a continuous force segment that:
/// - Starts when force exceeds 5kg threshold
/// - Ends when force drops below 5kg threshold
@freezed
class PullEntity with _$PullEntity {
  const PullEntity._();

  const factory PullEntity({
    /// Sequential index of this pull in the session (1-based)
    required int pullNumber,

    /// Hand used for this pull
    required HandSelection hand,

    /// All temporal data points for this pull
    required List<TemporalForceData> dataPoints,

    /// Maximum force achieved during this pull
    required double maxForce,

    /// Average force during this pull (excluding zeros)
    required double avgForce,

    /// Duration of the pull in milliseconds
    required double durationMs,

    /// Start timestamp relative to session start
    required double startTimestampMs,

    /// End timestamp relative to session start
    required double endTimestampMs,

    /// Sustainable force analysis (calculated for current window)
    SustainableForceResult? sustainableForceResult,

    /// Contact Strength (Early RFD at 100ms/200ms)
    ContactStrengthResult? contactStrengthResult,

    /// Rate of Force Development analysis (Rising phase 70%-100%)
    RfdResult? rfdResult,

    /// Sustain duration analysis (time above 90% of peak)
    SustainDurationResult? sustainDurationResult,

    /// Pull classification result
    PullClassificationResult? classificationResult,

    /// Hold time above 80% of peak (seconds)
    double? holdTime,
  }) = _PullEntity;

  /// Get duration in seconds
  double get durationSeconds => durationMs / 1000.0;

  /// Get formatted duration string
  String get formattedDuration {
    if (durationSeconds < 1) {
      return '${(durationSeconds * 1000).toInt()}ms';
    }
    // Tenths first, then split, so 59.96 s is "1m 0.0s", not "60.0s".
    final tenths = (durationSeconds * 10).round();
    if (tenths < 600) {
      return '${(tenths / 10).toStringAsFixed(1)}s';
    }
    final minutes = tenths ~/ 600;
    final remainingSeconds = (tenths % 600) / 10;
    return '${minutes}m ${remainingSeconds.toStringAsFixed(1)}s';
  }

  /// Get hand label for display
  String get handLabel => hand == HandSelection.left ? 'Left' : 'Right';

  /// Check if this is a valid pull (has data points and max force > threshold)
  bool get isValid => dataPoints.isNotEmpty && maxForce >= 5.0;
}
