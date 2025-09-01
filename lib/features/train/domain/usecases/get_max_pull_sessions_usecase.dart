import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/max_pull_session_entity.dart';
import '../repositories/max_pull_session_repository.dart';

class GetMaxPullSessionsUseCase {
  final MaxPullSessionRepository repository;

  GetMaxPullSessionsUseCase(this.repository);

  Future<Either<Failure, List<MaxPullSessionEntity>>> call(
    GetMaxPullSessionsParams params,
  ) async {
    switch (params.type) {
      case GetMaxPullSessionsType.all:
        return await repository.getMaxPullSessions(params.userId);
      
      case GetMaxPullSessionsType.recent:
        return await repository.getRecentMaxPullSessions(
          params.userId,
          limit: params.limit ?? 10,
        );
      
      case GetMaxPullSessionsType.paginated:
        return await repository.getPaginatedMaxPullSessions(
          params.userId,
          limit: params.limit ?? 20,
          offset: params.offset ?? 0,
        );
      
      case GetMaxPullSessionsType.byDateRange:
        if (params.startDate == null || params.endDate == null) {
          return const Left(ValidationFailure(
            'Start date and end date are required for date range queries',
            'missing_date_range',
          ));
        }
        return await repository.getMaxPullSessionsByDateRange(
          params.userId,
          params.startDate!,
          params.endDate!,
        );
      
      case GetMaxPullSessionsType.filtered:
        return await repository.getFilteredMaxPullSessions(
          params.userId,
          limit: params.limit ?? 20,
          offset: params.offset ?? 0,
          startDate: params.startDate,
          endDate: params.endDate,
          sessionRating: params.sessionRating,
          deviceId: params.deviceId,
        );
    }
  }
}

class GetSingleMaxPullSessionUseCase {
  final MaxPullSessionRepository repository;

  GetSingleMaxPullSessionUseCase(this.repository);

  Future<Either<Failure, MaxPullSessionEntity>> call(String sessionId) async {
    return await repository.getMaxPullSession(sessionId);
  }
}

enum GetMaxPullSessionsType {
  all,
  recent,
  paginated,
  byDateRange,
  filtered,
}

class GetMaxPullSessionsParams {
  final String userId;
  final GetMaxPullSessionsType type;
  final int? limit; // For recent sessions and pagination
  final int? offset; // For pagination
  final DateTime? startDate; // For date range queries
  final DateTime? endDate; // For date range queries
  final String? sessionRating; // For rating filter
  final String? deviceId; // For device filter

  GetMaxPullSessionsParams({
    required this.userId,
    required this.type,
    this.limit,
    this.offset,
    this.startDate,
    this.endDate,
    this.sessionRating,
    this.deviceId,
  });

  // Convenience factory constructors
  GetMaxPullSessionsParams.all(this.userId)
      : type = GetMaxPullSessionsType.all,
        limit = null,
        offset = null,
        startDate = null,
        endDate = null,
        sessionRating = null,
        deviceId = null;

  GetMaxPullSessionsParams.recent(this.userId, {this.limit = 10})
      : type = GetMaxPullSessionsType.recent,
        offset = null,
        startDate = null,
        endDate = null,
        sessionRating = null,
        deviceId = null;

  GetMaxPullSessionsParams.paginated(this.userId, {this.limit = 20, this.offset = 0})
      : type = GetMaxPullSessionsType.paginated,
        startDate = null,
        endDate = null,
        sessionRating = null,
        deviceId = null;

  GetMaxPullSessionsParams.byDateRange(
    this.userId,
    this.startDate,
    this.endDate,
  )   : type = GetMaxPullSessionsType.byDateRange,
        limit = null,
        offset = null,
        sessionRating = null,
        deviceId = null;

  GetMaxPullSessionsParams.filtered(
    this.userId, {
    this.limit = 20,
    this.offset = 0,
    this.startDate,
    this.endDate,
    this.sessionRating,
    this.deviceId,
  }) : type = GetMaxPullSessionsType.filtered;
}