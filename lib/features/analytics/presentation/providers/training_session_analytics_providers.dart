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
  print('🔍 [trainingSessionById] Loading session: $sessionId');

  final user = ref.watch(currentUserProvider);

  if (user == null) {
    print('❌ [trainingSessionById] No user logged in');
    return null;
  }

  print('✅ [trainingSessionById] User: ${user.id}');

  // Use global PowerSync database instance

  try {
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

    print('✅ [trainingSessionById] Query returned ${results.length} results');

    if (results.isEmpty) {
      print('⚠️ [trainingSessionById] No session found with id: $sessionId');
      return null;
    }

    print('✅ [trainingSessionById] Parsing session data...');
    final session = _parseTrainingSession(results.first);
    print('✅ [trainingSessionById] Session parsed successfully: ${session.trainingProfileSnapshot.name}');
    return session;
  } catch (e, stack) {
    print('❌ [trainingSessionById] Error: $e');
    print('❌ [trainingSessionById] Stack: $stack');
    rethrow;
  }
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
    climbingMetricsSnapshot = ClimbingMetricsSnapshot.fromJsonArray(metricsJson as List);
  }

  // Parse completion map from nested array (handle double-escaping)
  dynamic completionMapJson = row['completion_map'];
  if (completionMapJson is String) {
    completionMapJson = jsonDecode(completionMapJson);
    if (completionMapJson is String) {
      completionMapJson = jsonDecode(completionMapJson);
    }
  }

  print('🗺️ [completionMap] Raw data: $completionMapJson');
  print('🗺️ [completionMap] Type: ${completionMapJson.runtimeType}');

  // The completion_map format is: [[[hand, status, duration], [rest_marker, duration]], ...]
  // Where: [0/1, status, duration] = work rep, [2, duration] = rest period
  // We need to extract just the status (index 1) for WORK reps only (skip rest periods)
  final completionMap = (completionMapJson as List).map((set) {
    print('  🗺️ [Set] Data: $set');
    return (set as List)
        .where((rep) {
          // Filter: Only include work reps (hand 0 or 1), skip rest (marker 2)
          if (rep is List && rep.isNotEmpty) {
            final firstElement = rep[0];
            final isRest = (firstElement == 2 || (firstElement is num && firstElement.toInt() == 2));
            if (isRest) {
              print('    🗺️ [Rep] SKIPPING rest period: $rep');
              return false;
            }
            return true;
          }
          return true;
        })
        .map((rep) {
          if (rep is List && rep.length >= 2) {
            // Extract status from [hand, status, duration]
            final status = rep[1];
            print('    🗺️ [Rep] Extracting status: $status from $rep');
            return (status is num) ? status.toInt() : status as int;
          } else {
            // Fallback: assume it's already just the status
            print('    🗺️ [Rep] Using value directly: $rep');
            return rep as int;
          }
        })
        .toList();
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
