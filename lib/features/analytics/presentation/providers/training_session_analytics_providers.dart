import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../../../powersync.dart';
import '../../data/models/training_session_row_parser.dart';

part 'training_session_analytics_providers.g.dart';

/// Provider to fetch all training sessions for the current user
@riverpod
Future<List<TrainingSessionAnalyticsEntity>> trainingSessionsAnalytics(
    Ref ref) async {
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

  return results.map((row) => parseTrainingSessionRow(row)).toList();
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

    if (results.isEmpty) {
      return null;
    }

    final session = parseTrainingSessionRow(results.first);
    return session;
  } catch (e) {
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

  return results.map((row) => parseTrainingBreakdownRow(row)).toList();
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

  return results.map((row) => parseTrainingBreakdownRow(row)).toList();
}
