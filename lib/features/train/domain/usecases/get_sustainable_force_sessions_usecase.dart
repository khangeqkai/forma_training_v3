import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sustainable_force_session_entity.dart';
import '../repositories/sustainable_force_session_repository.dart';

class GetSustainableForceSessionsUseCase {
  final SustainableForceSessionRepository repository;

  GetSustainableForceSessionsUseCase(this.repository);

  Future<Either<Failure, List<SustainableForceSessionEntity>>> call(
    GetSustainableForceSessionsParams params,
  ) async {
    if (params.startDate != null && params.endDate != null) {
      return await repository.getSustainableForceSessionsByDateRange(
        params.userId,
        params.startDate!,
        params.endDate!,
      );
    } else if (params.limit != null) {
      return await repository.getRecentSustainableForceSessions(
        params.userId,
        params.limit!,
      );
    } else if (params.isPaginated) {
      return await repository.getSustainableForceSessionsPaginated(
        params.userId,
        limit: params.paginationLimit,
        offset: params.paginationOffset,
      );
    } else {
      return await repository.getSustainableForceSessions(params.userId);
    }
  }
}

class GetSustainableForceSessionsParams {
  final String userId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? limit;
  final bool isPaginated;
  final int? paginationLimit;
  final int? paginationOffset;

  GetSustainableForceSessionsParams({
    required this.userId,
    this.startDate,
    this.endDate,
    this.limit,
    this.isPaginated = false,
    this.paginationLimit,
    this.paginationOffset,
  });

  // Convenience constructors
  GetSustainableForceSessionsParams.all({required this.userId})
      : startDate = null,
        endDate = null,
        limit = null,
        isPaginated = false,
        paginationLimit = null,
        paginationOffset = null;

  GetSustainableForceSessionsParams.recent({
    required this.userId,
    required int this.limit,
  })  : startDate = null,
        endDate = null,
        isPaginated = false,
        paginationLimit = null,
        paginationOffset = null;

  GetSustainableForceSessionsParams.dateRange({
    required this.userId,
    required this.startDate,
    required this.endDate,
  })  : limit = null,
        isPaginated = false,
        paginationLimit = null,
        paginationOffset = null;

  GetSustainableForceSessionsParams.paginated({
    required this.userId,
    this.paginationLimit,
    this.paginationOffset,
  })  : startDate = null,
        endDate = null,
        limit = null,
        isPaginated = true;
}