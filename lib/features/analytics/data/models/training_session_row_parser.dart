import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/utils/stored_time.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';

/// Builds a training session from a `training_session` row.
TrainingSessionAnalyticsEntity parseTrainingSessionRow(
    Map<String, dynamic> row) {
  // Parse training profile snapshot from compact JSON (handle double-escaping)
  dynamic profileJson = row['training_profile_snapshot'];
  if (profileJson is String) {
    profileJson = jsonDecode(profileJson);
    if (profileJson is String) {
      profileJson = jsonDecode(profileJson);
    }
  }
  final profileSnapshot = TrainingProfileSnapshot.fromCompactJson(profileJson);

  // Parse device snapshot from JSON array (handle double-escaping)
  DeviceSnapshot? deviceSnapshot;
  if (row['device_snapshot'] != null) {
    dynamic deviceJson = row['device_snapshot'];
    if (deviceJson is String) {
      deviceJson = jsonDecode(deviceJson);
      if (deviceJson is String) {
        deviceJson = jsonDecode(deviceJson);
      }
    }
    deviceSnapshot = DeviceSnapshot.fromJsonArray(deviceJson as List);
  }

  // Parse climbing metrics snapshot from JSON array (handle double-escaping)
  ClimbingMetricsSnapshot? climbingMetricsSnapshot;
  if (row['climbing_metrics_snapshot'] != null) {
    dynamic metricsJson = row['climbing_metrics_snapshot'];
    if (metricsJson is String) {
      metricsJson = jsonDecode(metricsJson);
      if (metricsJson is String) {
        metricsJson = jsonDecode(metricsJson);
      }
    }
    climbingMetricsSnapshot =
        ClimbingMetricsSnapshot.fromJsonArray(metricsJson as List);
  }

  // Parse completion map from nested array (handle double-escaping)
  dynamic completionMapJson = row['completion_map'];
  if (completionMapJson is String) {
    completionMapJson = jsonDecode(completionMapJson);
    if (completionMapJson is String) {
      completionMapJson = jsonDecode(completionMapJson);
    }
  }

  // The completion_map format is: [[[hand, status, duration], [rest_marker, duration]], ...]
  // Where: [0/1, status, duration] = work rep, [2, duration] = rest period
  // We need to extract just the status (index 1) for WORK reps only (skip rest periods)
  final completionMap = (completionMapJson as List).map((set) {
    return (set as List).where((rep) {
      // Filter: Only include work reps (hand 0 or 1), skip rest (marker 2)
      if (rep is List && rep.isNotEmpty) {
        final firstElement = rep[0];
        final isRest = (firstElement == 2 ||
            (firstElement is num && firstElement.toInt() == 2));
        if (isRest) {
          return false;
        }
        return true;
      }
      return true;
    }).map((rep) {
      if (rep is List && rep.length >= 2) {
        // Extract status from [hand, status, duration]
        final status = rep[1];
        return (status is num) ? status.toInt() : status as int;
      } else {
        // Fallback: assume it's already just the status
        return rep as int;
      }
    }).toList();
  }).toList();

  return TrainingSessionAnalyticsEntity(
    id: row['id'] as String,
    userId: row['user_id'] as String,
    trainingProfileSnapshot: profileSnapshot,
    sessionRating: row['session_rating'] as String,
    deviceSnapshot: deviceSnapshot,
    notes: row['notes'] as String?,
    climbingMetricsSnapshot: climbingMetricsSnapshot,
    completionMap: completionMap,
    actualDurationSeconds: (row['actual_duration_seconds'] as num).toDouble(),
    allRepsCompleted: (row['all_reps_completed'] as int) == 1,
    startedAt: StoredTime.parseWallClock(row['started_at'] as String),
    completedAt: StoredTime.parseWallClock(row['completed_at'] as String),
    createdAt: StoredTime.parseWallClock(row['created_at'] as String),
  );
}

/// Builds a rep from a `training_breakdown` row. A row read without
/// `temporal_blob_data` simply has no force samples.
TrainingBreakdownAnalyticsEntity parseTrainingBreakdownRow(
    Map<String, dynamic> row) {
  // Parse temporal blob data (base64 encoded)
  // A rep with damaged stored text must not take the whole session page
  // down with it: it is flagged instead, and the export reports it.
  Uint8List? temporalBlobData;
  var temporalBlobUnreadable = false;
  final storedBlob = row['temporal_blob_data'] as String?;
  if (storedBlob != null && storedBlob.isNotEmpty) {
    try {
      temporalBlobData = base64Decode(storedBlob);
    } on FormatException {
      temporalBlobUnreadable = true;
    }
  }

  return TrainingBreakdownAnalyticsEntity(
    id: row['id'] as String,
    userId: row['user_id'] as String,
    sessionId: row['session_id'] as String,
    setIndex: row['set_index'] as int,
    repIndex: row['rep_index'] as int,
    repType: row['rep_type'] as String,
    actualDurationSeconds: (row['actual_duration_seconds'] as num).toDouble(),
    actualMaxForce: row['actual_max_force'] != null
        ? (row['actual_max_force'] as num).toDouble()
        : null,
    actualAvgForce: row['actual_avg_force'] != null
        ? (row['actual_avg_force'] as num).toDouble()
        : null,
    timeAboveTargetSeconds:
        (row['time_above_target_seconds'] as num).toDouble(),
    repOutcome: row['rep_outcome'] as String,
    temporalBlobData: temporalBlobData,
    temporalBlobUnreadable: temporalBlobUnreadable,
    startedAt: StoredTime.parseWallClock(row['started_at'] as String),
    completedAt: StoredTime.parseWallClock(row['completed_at'] as String),
    createdAt: StoredTime.parseWallClock(row['created_at'] as String),
  );
}
