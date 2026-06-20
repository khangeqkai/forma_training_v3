import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';

/// Local (PowerSync) data source that owns ALL direct database access for
/// persisting a completed structured training session.
///
/// This is the only layer permitted to talk to `db` for training-session save.
/// PowerSync handles syncing the inserted rows to the remote backend.
abstract class TrainingSessionSaveLocalDataSource {
  /// Fetch the local breakdown records captured during a session, ordered by
  /// start time, so the caller can build summaries and snapshots.
  Future<List<Map<String, dynamic>>> getLocalBreakdownRecords(
    String sessionTempId,
  );

  /// Persist a completed session: insert the session row, copy each local
  /// breakdown record into the synced breakdown table, then clear the local
  /// records for [sessionTempId].
  Future<void> persistSession({
    required String sessionId,
    required String userId,
    required String sessionTempId,
    required String trainingProfileSnapshotJson,
    String? sessionRating,
    String? deviceSnapshotJson,
    String? notes,
    String? climbingMetricsSnapshotJson,
    required String completionMapJson,
    required double sessionDuration,
    required bool allRepsCompleted,
    required String startedAt,
    required String completedAt,
    required List<Map<String, dynamic>> breakdownRecords,
  });

  /// Discard a session by clearing its local breakdown records.
  Future<void> discardSession(String sessionTempId);
}

class TrainingSessionSaveLocalDataSourceImpl
    implements TrainingSessionSaveLocalDataSource {
  @override
  Future<List<Map<String, dynamic>>> getLocalBreakdownRecords(
    String sessionTempId,
  ) async {
    return await db.getAll(
      'SELECT * FROM $trainingBreakdownLocalTable WHERE session_temp_id = ? ORDER BY started_at ASC',
      [sessionTempId],
    );
  }

  @override
  Future<void> persistSession({
    required String sessionId,
    required String userId,
    required String sessionTempId,
    required String trainingProfileSnapshotJson,
    String? sessionRating,
    String? deviceSnapshotJson,
    String? notes,
    String? climbingMetricsSnapshotJson,
    required String completionMapJson,
    required double sessionDuration,
    required bool allRepsCompleted,
    required String startedAt,
    required String completedAt,
    required List<Map<String, dynamic>> breakdownRecords,
  }) async {
    // Persist the session, its breakdowns, and the local-table cleanup as a
    // single atomic unit. A mid-loop failure rolls everything back, so we never
    // leave an orphaned session row, partial breakdowns, or stale temp records.
    await db.writeTransaction((tx) async {
      // Insert training_session record with all metadata
      await tx.execute(
        '''
        INSERT INTO $trainingSessionTable
        (id, user_id, training_profile_snapshot,
         session_rating, device_snapshot, notes, climbing_metrics_snapshot,
         completion_map, actual_duration_seconds, all_reps_completed,
         started_at, completed_at, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          sessionId,
          userId,
          trainingProfileSnapshotJson,
          sessionRating,
          deviceSnapshotJson,
          notes,
          climbingMetricsSnapshotJson,
          completionMapJson,
          sessionDuration,
          allRepsCompleted ? 1 : 0,
          startedAt,
          completedAt,
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
        ],
      );

      // Insert each record with proper UUID and user_id
      for (final record in breakdownRecords) {
        await tx.execute(
          '''
          INSERT INTO $trainingBreakdownTable
          (id, user_id, session_id, set_index, rep_index, rep_type, actual_duration_seconds,
           actual_max_force, actual_avg_force, time_above_target_seconds,
           rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            const Uuid().v4(),
            userId,
            sessionId,
            record['set_index'],
            record['rep_index'],
            record['rep_type'], // 'work' or 'rest'
            record['actual_duration_seconds'],
            record['actual_max_force'],
            record['actual_avg_force'],
            record['time_above_target_seconds'],
            record['rep_outcome'],
            record['temporal_blob_data'],
            record['started_at'],
            record['completed_at'],
            DateTime.now().toIso8601String(),
          ],
        );
      }

      // Clear local table
      await tx.execute(
        'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
        [sessionTempId],
      );
    });

    debugPrint('✅ [SaveSession] Training session record inserted');
    debugPrint(
        '✅ [SaveSession] ${breakdownRecords.length} breakdown records copied to synced table');
    debugPrint('🧹 [SaveSession] Local breakdown records cleared');
  }

  @override
  Future<void> discardSession(String sessionTempId) async {
    debugPrint('🗑️ [SaveSession] Discarding session...');

    await db.execute(
      'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
      [sessionTempId],
    );

    debugPrint('✅ [SaveSession] Session discarded successfully');
  }
}
