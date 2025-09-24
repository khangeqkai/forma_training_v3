import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sustainable_force_session_entity.dart';

abstract class SustainableForceSessionRepository {
  /// Create a new sustainable force session
  Future<Either<Failure, SustainableForceSessionEntity>> createSustainableForceSession(
    SustainableForceSessionEntity session,
  );

  /// Get all sustainable force sessions for a user
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessions(
    String userId,
  );

  /// Get sustainable force sessions by date range
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Delete a sustainable force session
  Future<Either<Failure, void>> deleteSustainableForceSession(String sessionId);

  /// Get session by ID
  Future<Either<Failure, SustainableForceSessionEntity>> getSustainableForceSessionById(String sessionId);

  /// Update an existing sustainable force session
  Future<Either<Failure, SustainableForceSessionEntity>> updateSustainableForceSession(
    SustainableForceSessionEntity session,
  );

  /// Get recent sustainable force sessions (limited by count)
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getRecentSustainableForceSessions(
    String userId,
    int limit,
  );

  /// Get sustainable force sessions with pagination
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessionsPaginated(
    String userId, {
    int? limit,
    int? offset,
  });
}