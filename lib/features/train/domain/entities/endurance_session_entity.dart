import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'endurance_session_entity.freezed.dart';

/// Endurance session data structure following lean storage philosophy
/// Stores only essential fields that cannot be computed from other data
@freezed
class EnduranceSessionEntity with _$EnduranceSessionEntity {
  const factory EnduranceSessionEntity({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    
    // Session rating and notes (similar to max pull sessions)
    @JsonKey(name: 'session_rating') String? sessionRating,
    String? notes,
    
    // Session-level essential fields (cannot be computed)
    @JsonKey(name: 'session_duration_seconds') required int sessionDurationSeconds,
    @JsonKey(name: 'total_work_time_seconds') required int totalWorkTimeSeconds,
    
    // Training effort totals (force-time integral per hand)
    @JsonKey(name: 'left_effort_total') required double leftEffortTotal,
    @JsonKey(name: 'right_effort_total') required double rightEffortTotal,
    
    // Per-rep JSON data (detailed performance data separated by hand)
    @JsonKey(name: 'per_rep_json') required Map<String, dynamic> perRepJson,
    
    // Snapshots for historical preservation (original data at session time)
    @JsonKey(name: 'endurance_profile_snapshot') required Map<String, dynamic> enduranceProfileSnapshot,
    @JsonKey(name: 'device_snapshot') required Map<String, dynamic> deviceSnapshot,
    @JsonKey(name: 'user_profile_snapshot') required Map<String, dynamic> userProfileSnapshot,
    @JsonKey(name: 'max_pull_snapshot') required Map<String, dynamic> maxPullSnapshot,
    
    // Temporal data blob (compressed 60Hz force data for entire session)
    @JsonKey(name: 'temporal_data_blob', includeFromJson: false, includeToJson: false) Uint8List? temporalDataBlob,
    
    // Timestamps
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _EnduranceSessionEntity;
}

/// Extension methods for EnduranceSessionEntity business logic
extension EnduranceSessionEntityX on EnduranceSessionEntity {
  /// Calculate total rest time (session duration - total work time)
  int get totalRestTimeSeconds {
    return sessionDurationSeconds - totalWorkTimeSeconds;
  }

  /// Calculate work-to-rest ratio
  double get workToRestRatio {
    if (totalRestTimeSeconds == 0) return double.infinity;
    return totalWorkTimeSeconds / totalRestTimeSeconds;
  }

  /// Get session duration as Duration object
  Duration get sessionDuration {
    return Duration(seconds: sessionDurationSeconds);
  }

  /// Get total work time as Duration object
  Duration get totalWorkTime {
    return Duration(seconds: totalWorkTimeSeconds);
  }

  /// Get total rest time as Duration object  
  Duration get totalRestTime {
    return Duration(seconds: totalRestTimeSeconds);
  }

  /// Check if session has temporal data blob
  bool get hasTemporalData {
    return temporalDataBlob != null && temporalDataBlob!.isNotEmpty;
  }

  /// Get completed reps for left hand from per-rep JSON
  int get leftCompletedReps {
    final leftHandData = perRepJson['left_hand'] as Map<String, dynamic>? ?? {};
    int count = 0;
    for (final setData in leftHandData.values) {
      if (setData is Map<String, dynamic>) {
        for (final repData in setData.values) {
          if (repData is Map<String, dynamic> && repData['status'] == 'completed') {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Get completed reps for right hand from per-rep JSON
  int get rightCompletedReps {
    final rightHandData = perRepJson['right_hand'] as Map<String, dynamic>? ?? {};
    int count = 0;
    for (final setData in rightHandData.values) {
      if (setData is Map<String, dynamic>) {
        for (final repData in setData.values) {
          if (repData is Map<String, dynamic> && repData['status'] == 'completed') {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Get failed reps for left hand from per-rep JSON
  int get leftFailedReps {
    final leftHandData = perRepJson['left_hand'] as Map<String, dynamic>? ?? {};
    int count = 0;
    for (final setData in leftHandData.values) {
      if (setData is Map<String, dynamic>) {
        for (final repData in setData.values) {
          if (repData is Map<String, dynamic> && repData['status'] == 'failed') {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Get failed reps for right hand from per-rep JSON
  int get rightFailedReps {
    final rightHandData = perRepJson['right_hand'] as Map<String, dynamic>? ?? {};
    int count = 0;
    for (final setData in rightHandData.values) {
      if (setData is Map<String, dynamic>) {
        for (final repData in setData.values) {
          if (repData is Map<String, dynamic> && repData['status'] == 'failed') {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Get total completed reps (both hands)
  int get totalCompletedReps {
    return leftCompletedReps + rightCompletedReps;
  }

  /// Get total failed reps (both hands)
  int get totalFailedReps {
    return leftFailedReps + rightFailedReps;
  }

  /// Get total reps attempted (both hands)
  int get totalRepsAttempted {
    return totalCompletedReps + totalFailedReps;
  }

  /// Calculate overall success rate (0.0 to 1.0)
  double get successRate {
    if (totalRepsAttempted == 0) return 0.0;
    return totalCompletedReps / totalRepsAttempted;
  }

  /// Get device name from device snapshot
  String? get deviceName {
    return deviceSnapshot['name'] as String?;
  }

  /// Get device size from device snapshot
  double? get deviceSizeMm {
    return deviceSnapshot['size_mm'] as double?;
  }

  /// Get user weight from user profile snapshot
  double? get userWeight {
    return userProfileSnapshot['weight_kg'] as double?;
  }

  /// Get max pull values from snapshot
  Map<String, double> get maxPullValues {
    return {
      'left': (maxPullSnapshot['left_hand_max_pull'] as num?)?.toDouble() ?? 0.0,
      'right': (maxPullSnapshot['right_hand_max_pull'] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get session age (time since creation)
  Duration get sessionAge {
    return DateTime.now().difference(createdAt);
  }

  /// Check if this session used both hands
  bool get usedBothHands {
    final targetHands = enduranceProfileSnapshot['target_hands'] as String? ?? '';
    return targetHands == 'both';
  }

  /// Get training profile name from snapshot
  String get profileName {
    return enduranceProfileSnapshot['name'] as String? ?? 'Unknown Profile';
  }
}

