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
  byDateRange,
}

class GetMaxPullSessionsParams {
  final String userId;
  final GetMaxPullSessionsType type;
  final int? limit; // For recent sessions
  final DateTime? startDate; // For date range queries
  final DateTime? endDate; // For date range queries

  GetMaxPullSessionsParams({
    required this.userId,
    required this.type,
    this.limit,
    this.startDate,
    this.endDate,
  });

  // Convenience factory constructors
  GetMaxPullSessionsParams.all(String userId)
      : userId = userId,
        type = GetMaxPullSessionsType.all,
        limit = null,
        startDate = null,
        endDate = null;

  GetMaxPullSessionsParams.recent(String userId, {int limit = 10})
      : userId = userId,
        type = GetMaxPullSessionsType.recent,
        limit = limit,
        startDate = null,
        endDate = null;

  GetMaxPullSessionsParams.byDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  )   : userId = userId,
        type = GetMaxPullSessionsType.byDateRange,
        limit = null,
        startDate = startDate,
        endDate = endDate;
}