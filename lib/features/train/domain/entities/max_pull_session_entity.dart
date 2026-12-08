import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'max_pull_session_entity.freezed.dart';

@freezed
class MaxPullSessionEntity with _$MaxPullSessionEntity {
  const factory MaxPullSessionEntity({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'session_rating') required String sessionRating,
    @JsonKey(name: 'device_id') String? deviceId,
    // Device snapshot fields for historical preservation
    @JsonKey(name: 'device_name') String? deviceName,
    @JsonKey(name: 'device_size_mm') double? deviceSizeMm,
    @JsonKey(name: 'device_color_hex') String? deviceColorHex,
    String? notes,
    @JsonKey(name: 'current_weight') double? currentWeight,
    @JsonKey(name: 'bouldering_scale') String? boulderingScale,
    @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
    @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
    @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
    @JsonKey(name: 'max_pull_left') required double maxPullLeft,
    @JsonKey(name: 'max_pull_right') required double maxPullRight,
    @JsonKey(name: 'workload_left') required double workloadLeft,
    @JsonKey(name: 'workload_right') required double workloadRight,
    @JsonKey(name: 'temporal_data_blob', includeFromJson: false, includeToJson: false) Uint8List? temporalDataBlob,
    /// True when the row holds a force recording that could not be read
    /// (its stored text is not valid Base64). [temporalDataBlob] is then null,
    /// but the session did record force data.
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool temporalDataUnreadable,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _MaxPullSessionEntity;
}

/// Extension methods for MaxPullSessionEntity business logic
extension MaxPullSessionEntityX on MaxPullSessionEntity {
  /// Get the maximum pull value across both hands
  double get overallMaxPull {
    return maxPullLeft > maxPullRight ? maxPullLeft : maxPullRight;
  }

  /// Check if this is a balanced session (both hands worked)
  bool get isBalancedSession {
    return maxPullLeft > 0 && maxPullRight > 0;
  }

  /// Get the dominant hand based on max pull values
  String get dominantHand {
    if (maxPullLeft == maxPullRight) return 'balanced';
    return maxPullLeft > maxPullRight ? 'left' : 'right';
  }

  /// Check if session has valid climbing grade data
  bool get hasClimbingGradeData {
    return (boulderingScale?.isNotEmpty == true && boulderingGrade?.isNotEmpty == true) ||
           (sportClimbingScale?.isNotEmpty == true && sportClimbingGrade?.isNotEmpty == true);
  }

  /// Get session duration (for future use if we add session timing)
  Duration get sessionAge {
    return DateTime.now().difference(createdAt);
  }
}