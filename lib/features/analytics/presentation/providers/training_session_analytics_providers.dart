import 'dart:convert';
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../../../powersync.dart';

part 'training_session_analytics_providers.g.dart';

/// Provider to fetch all training sessions for the current user
@riverpod
Future<List<TrainingSessionAnalyticsEntity>> trainingSessionsAnalytics(Ref ref) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return [];
  }

  // Use global PowerSync database instance

  final results = await db.getAll(
    '''
    SELECT id, user_id, training_profile_snapshot, session_rating,
           device_snapshot, notes, climbing_metrics_snapshot, completion_map,
           actual_duration_seconds, all_reps_completed, started_at, completed_at, created_at
    FROM training_session
    WHERE user_id = ?
    ORDER BY completed_at DESC
    LIMIT 50
    ''',
    [user.id],
  );

  return results.map((row) => _parseTrainingSession(row)).toList();
}

/// Provider to fetch a single training session by ID
@riverpod
Future<TrainingSessionAnalyticsEntity?> trainingSessionById(
  Ref ref,
  String sessionId,
) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return null;
  }

  // Use global PowerSync database instance

  final results = await db.getAll(
    '''
    SELECT id, user_id, training_profile_snapshot, session_rating,
           device_snapshot, notes, climbing_metrics_snapshot, completion_map,
           actual_duration_seconds, all_reps_completed, started_at, completed_at, created_at
    FROM training_session
    WHERE id = ? AND user_id = ?
    LIMIT 1
    ''',
    [sessionId, user.id],
  );

  if (results.isEmpty) {
    return null;
  }

  return _parseTrainingSession(results.first);
}

/// Provider to fetch breakdown records for a training session
@riverpod
Future<List<TrainingBreakdownAnalyticsEntity>> trainingBreakdownBySession(
  Ref ref,
  String sessionId,
) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return [];
  }

  // Use global PowerSync database instance

  final results = await db.getAll(
    '''
    SELECT id, user_id, session_id, set_index, rep_index, rep_type,
           actual_duration_seconds, actual_max_force, actual_avg_force,
           time_above_target_seconds, rep_outcome, temporal_blob_data,
           started_at, completed_at, created_at
    FROM training_breakdown
    WHERE session_id = ? AND user_id = ?
    ORDER BY set_index ASC, rep_index ASC
    ''',
    [sessionId, user.id],
  );

  return results.map((row) => _parseTrainingBreakdown(row)).toList();
}

/// Provider to fetch breakdown records for a specific set
@riverpod
Future<List<TrainingBreakdownAnalyticsEntity>> trainingBreakdownBySet(
  Ref ref,
  String sessionId,
  int setIndex,
) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return [];
  }

  // Use global PowerSync database instance

  final results = await db.getAll(
    '''
    SELECT id, user_id, session_id, set_index, rep_index, rep_type,
           actual_duration_seconds, actual_max_force, actual_avg_force,
           time_above_target_seconds, rep_outcome, temporal_blob_data,
           started_at, completed_at, created_at
    FROM training_breakdown
    WHERE session_id = ? AND user_id = ? AND set_index = ?
    ORDER BY rep_index ASC
    ''',
    [sessionId, user.id, setIndex],
  );

  return results.map((row) => _parseTrainingBreakdown(row)).toList();
}

/// Helper function to parse training session from database row
TrainingSessionAnalyticsEntity _parseTrainingSession(Map<String, dynamic> row) {
  // Parse training profile snapshot from compact JSON
  final profileSnapshotJson = jsonDecode(row['training_profile_snapshot'] as String);
  final profileSnapshot = TrainingProfileSnapshot.fromCompactJson(profileSnapshotJson);

  // Parse device snapshot from JSON array
  DeviceSnapshot? deviceSnapshot;
  if (row['device_snapshot'] != null) {
    final deviceArray = jsonDecode(row['device_snapshot'] as String) as List;
    deviceSnapshot = DeviceSnapshot.fromJsonArray(deviceArray);
  }

  // Parse climbing metrics snapshot from JSON array
  ClimbingMetricsSnapshot? climbingMetricsSnapshot;
  if (row['climbing_metrics_snapshot'] != null) {
    final metricsArray = jsonDecode(row['climbing_metrics_snapshot'] as String) as List;
    climbingMetricsSnapshot = ClimbingMetricsSnapshot.fromJsonArray(metricsArray);
  }

  // Parse completion map from nested array
  final completionMapJson = jsonDecode(row['completion_map'] as String) as List;
  final completionMap = completionMapJson
      .map((set) => (set as List).map((rep) => rep as int).toList())
      .toList();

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
    startedAt: DateTime.parse(row['started_at'] as String),
    completedAt: DateTime.parse(row['completed_at'] as String),
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

/// Helper function to parse training breakdown from database row
TrainingBreakdownAnalyticsEntity _parseTrainingBreakdown(Map<String, dynamic> row) {
  // Parse temporal blob data (base64 encoded)
  Uint8List? temporalBlobData;
  if (row['temporal_blob_data'] != null && (row['temporal_blob_data'] as String).isNotEmpty) {
    temporalBlobData = base64Decode(row['temporal_blob_data'] as String);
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
    timeAboveTargetSeconds: (row['time_above_target_seconds'] as num).toDouble(),
    repOutcome: row['rep_outcome'] as String,
    temporalBlobData: temporalBlobData,
    startedAt: DateTime.parse(row['started_at'] as String),
    completedAt: DateTime.parse(row['completed_at'] as String),
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}
