import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sustainable_force_session_entity.dart';
import '../../domain/repositories/sustainable_force_session_repository.dart';
import '../datasources/sustainable_force_session_remote_datasource.dart';
import '../datasources/sustainable_force_session_local_datasource.dart';
import '../models/sustainable_force_session_model.dart';

class SustainableForceSessionRepositoryImpl implements SustainableForceSessionRepository {
  final SustainableForceSessionRemoteDataSource remoteDataSource;
  final SustainableForceSessionLocalDataSource localDataSource;

  SustainableForceSessionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, SustainableForceSessionEntity>> createSustainableForceSession(
      SustainableForceSessionEntity session) async {
    try {
      final model = SustainableForceSessionModelX.fromEntity(session);

      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createSustainableForceSession(model);

      final entity = result.toEntity();
      return Right(entity);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create sustainable force session',
        'create_sustainable_force_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, SustainableForceSessionEntity>> getSustainableForceSessionById(
      String sessionId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getSustainableForceSession(sessionId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getSustainableForceSession(sessionId);
        // Store in local database for future use
        await localDataSource.createSustainableForceSession(remoteResult);
        return Right(remoteResult.toEntity());
      } catch (e) {
        // Remote fetch failed, but local was empty
        return const Left(DatabaseFailure(
          'Sustainable force session not found',
          'sustainable_force_session_not_found',
        ));
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get sustainable force session. Please try again.',
        'get_sustainable_force_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessions(
      String userId) async {
    try {
      // Use local data source for offline-first approach
      final models = await localDataSource.getSustainableForceSessions(userId);
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get sustainable force sessions. Please try again.',
        'get_sustainable_force_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessionsByDateRange(
      String userId, DateTime startDate, DateTime endDate) async {
    try {
      final models = await localDataSource.getSustainableForceSessionsByDateRange(
        userId,
        startDate,
        endDate,
      );
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get sustainable force sessions by date range. Please try again.',
        'get_sustainable_force_sessions_by_date_range_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSustainableForceSession(String sessionId) async {
    try {
      await localDataSource.deleteSustainableForceSession(sessionId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete sustainable force session. Please try again.',
        'delete_sustainable_force_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, SustainableForceSessionEntity>> updateSustainableForceSession(
      SustainableForceSessionEntity session) async {
    try {
      final model = SustainableForceSessionModelX.fromEntity(session);
      final result = await localDataSource.updateSustainableForceSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update sustainable force session. Please try again.',
        'update_sustainable_force_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getRecentSustainableForceSessions(
      String userId, int limit) async {
    try {
      final models = await localDataSource.getRecentSustainableForceSessions(userId, limit);
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get recent sustainable force sessions. Please try again.',
        'get_recent_sustainable_force_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<SustainableForceSessionEntity>>> getSustainableForceSessionsPaginated(
      String userId, {int? limit, int? offset}) async {
    try {
      final models = await localDataSource.getSustainableForceSessionsPaginated(
        userId,
        limit: limit,
        offset: offset,
      );
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get sustainable force sessions paginated. Please try again.',
        'get_sustainable_force_sessions_paginated_failed',
      ));
    }
  }
}