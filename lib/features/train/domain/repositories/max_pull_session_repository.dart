import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/max_pull_session_entity.dart';
import '../entities/max_pull_test_entity.dart';

abstract class MaxPullSessionRepository {
  /// Create a new max pull session
  Future<Either<Failure, MaxPullSessionEntity>> createMaxPullSession(
    MaxPullSessionEntity session,
  );

  /// Get a specific max pull session by ID
  Future<Either<Failure, MaxPullSessionEntity>> getMaxPullSession(
    String sessionId,
  );

  /// Get all max pull sessions for a user
  Future<Either<Failure, List<MaxPullSessionEntity>>> getMaxPullSessions(
    String userId,
  );

  /// Get recent max pull sessions for a user (last N sessions)
  Future<Either<Failure, List<MaxPullSessionEntity>>> getRecentMaxPullSessions(
    String userId, {
    int limit = 10,
  });

  /// Get paginated max pull sessions for a user
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getPaginatedMaxPullSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
  });

  /// Update an existing max pull session
  Future<Either<Failure, MaxPullSessionEntity>> updateMaxPullSession(
    MaxPullSessionEntity session,
  );

  /// Delete a max pull session
  Future<Either<Failure, void>> deleteMaxPullSession(
    String sessionId,
  );

  /// Get max pull sessions within a date range
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Watch max pull sessions for a user (for reactive UI)
  Stream<List<MaxPullSessionEntity>> watchMaxPullSessions(String userId);

  /// The device's tests without force recordings, newest first, re-emitted
  /// whenever one is saved, edited or deleted. Reads the local database.
  Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
    String userId,
    String deviceId,
  );

  /// Get max pull sessions for a specific device
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDevice(
    String userId,
    String deviceId,
  );

  /// Get max pull sessions for a specific device within a date range
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Get filtered and paginated max pull sessions
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getFilteredMaxPullSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  });
}
