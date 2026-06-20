import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';

/// Repository contract for persisting a completed structured training session.
///
/// Hides all database access behind the data layer so the presentation layer
/// never touches infrastructure directly.
abstract class TrainingSessionSaveRepository {
  /// Fetch the local breakdown records captured during the session identified
  /// by [sessionTempId], ordered by start time.
  Future<Either<Failure, List<Map<String, dynamic>>>> getLocalBreakdownRecords(
    String sessionTempId,
  );

  /// Persist a completed session: insert the session row, copy each breakdown
  /// record into the synced table, then clear the local records.
  Future<Either<Failure, void>> persistSession({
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
  Future<Either<Failure, void>> discardSession(String sessionTempId);
}
