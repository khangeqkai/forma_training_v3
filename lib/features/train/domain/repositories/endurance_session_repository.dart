import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_session_entity.dart';

abstract class EnduranceSessionRepository {
  /// Create a new endurance session
  Future<Either<Failure, EnduranceSessionEntity>> createEnduranceSession(
    EnduranceSessionEntity session,
  );

  /// Get a specific endurance session by ID
  Future<Either<Failure, EnduranceSessionEntity>> getEnduranceSession(
    String sessionId,
  );

  /// Get all endurance sessions for a user
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessions(
    String userId,
  );

  /// Get recent endurance sessions for a user (last N sessions)
  Future<Either<Failure, List<EnduranceSessionEntity>>> getRecentEnduranceSessions(
    String userId, {
    int limit = 10,
  });

  /// Update an existing endurance session
  Future<Either<Failure, EnduranceSessionEntity>> updateEnduranceSession(
    EnduranceSessionEntity session,
  );

  /// Delete an endurance session
  Future<Either<Failure, void>> deleteEnduranceSession(
    String sessionId,
  );

  /// Get endurance sessions within a date range
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Watch endurance sessions for a user (for reactive UI)
  Stream<List<EnduranceSessionEntity>> watchEnduranceSessions(String userId);

  /// Get endurance sessions for a specific device
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDevice(
    String userId,
    String deviceId,
  );

  /// Get endurance sessions for a specific device within a date range
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Get endurance sessions for a specific endurance profile
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByProfile(
    String userId,
    String profileName,
  );

  /// Get endurance sessions statistics for a user
  Future<Either<Failure, EnduranceSessionStats>> getEnduranceSessionStats(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  });
}

/// Statistics computed from endurance sessions
class EnduranceSessionStats {
  final int totalSessions;
  final int totalCompletedReps;
  final int totalFailedReps;
  final double averageSuccessRate;
  final Duration totalWorkTime;
  final Duration totalSessionTime;
  final double averageWorkToRestRatio;
  final Map<String, int> deviceUsage; // device_id -> session_count
  final Map<String, int> profileUsage; // profile_name -> session_count

  const EnduranceSessionStats({
    required this.totalSessions,
    required this.totalCompletedReps,
    required this.totalFailedReps,
    required this.averageSuccessRate,
    required this.totalWorkTime,
    required this.totalSessionTime,
    required this.averageWorkToRestRatio,
    required this.deviceUsage,
    required this.profileUsage,
  });
}