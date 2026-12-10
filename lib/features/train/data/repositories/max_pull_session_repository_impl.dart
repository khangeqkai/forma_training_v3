import '../../../../core/errors/failures.dart';
import '../../../../core/services/local_sync_status.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/max_pull_test_entity.dart';
import '../../domain/repositories/max_pull_session_repository.dart';
import '../datasources/max_pull_session_local_datasource.dart';
import '../models/max_pull_session_model.dart';

/// Max pull sessions, read from and written to the local database only.
/// PowerSync syncs them with the server; see [LocalSyncStatus].
class MaxPullSessionRepositoryImpl implements MaxPullSessionRepository {
  final MaxPullSessionLocalDataSource localDataSource;
  final LocalSyncStatus syncStatus;

  MaxPullSessionRepositoryImpl({
    required this.localDataSource,
    this.syncStatus = const LocalSyncStatus(),
  });

  @override
  Future<Either<Failure, MaxPullSessionEntity>> createMaxPullSession(
      MaxPullSessionEntity session) async {
    try {
      final model = MaxPullSessionModelX.fromEntity(session);
      final result = await localDataSource.createMaxPullSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to create max pull session: $e',
        'create_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, MaxPullSessionEntity>> getMaxPullSession(
      String sessionId) async {
    try {
      final localResult = await localDataSource.getMaxPullSession(sessionId);
      if (localResult != null) return Right(localResult.toEntity());
      if (!syncStatus.hasSynced) return const Left(LocalSyncStatus.notSyncedYet);
      return const Left(DatabaseFailure(
        'Max pull session not found.',
        'max_pull_session_not_found',
      ));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to get max pull session: $e',
        'get_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>> getMaxPullSessions(
          String userId) =>
      _list(() => localDataSource.getMaxPullSessions(userId),
          'get_max_pull_sessions_failed');

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>> getRecentMaxPullSessions(
          String userId,
          {int limit = 10}) =>
      _list(() => localDataSource.getRecentMaxPullSessions(userId, limit),
          'get_recent_max_pull_sessions_failed');

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getPaginatedMaxPullSessions(String userId,
              {int limit = 20, int offset = 0}) =>
          _list(
              () => localDataSource.getPaginatedMaxPullSessions(
                  userId, limit, offset),
              'get_paginated_max_pull_sessions_failed');

  @override
  Future<Either<Failure, MaxPullSessionEntity>> updateMaxPullSession(
      MaxPullSessionEntity session) async {
    try {
      final model = MaxPullSessionModelX.fromEntity(session);
      final result = await localDataSource.updateMaxPullSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to update max pull session: $e',
        'update_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMaxPullSession(String sessionId) async {
    try {
      await localDataSource.deleteMaxPullSession(sessionId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to delete max pull session: $e',
        'delete_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDateRange(
              String userId, DateTime startDate, DateTime endDate) =>
          _list(
              () => localDataSource.getMaxPullSessionsByDateRange(
                  userId, startDate, endDate),
              'get_max_pull_sessions_by_date_range_failed');

  @override
  Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
      String userId, String deviceId) {
    return localDataSource.watchMaxPullTestsByDevice(userId, deviceId);
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDevice(String userId, String deviceId) => _list(
          () => localDataSource.getMaxPullSessionsByDevice(userId, deviceId),
          'get_max_pull_sessions_by_device_failed');

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDeviceAndDateRange(String userId, String deviceId,
              DateTime startDate, DateTime endDate) =>
          _list(
              () => localDataSource.getMaxPullSessionsByDeviceAndDateRange(
                  userId, deviceId, startDate, endDate),
              'get_max_pull_sessions_by_device_and_date_range_failed');

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getFilteredMaxPullSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  }) =>
          _list(
              () => localDataSource.getFilteredMaxPullSessions(
                    userId,
                    limit: limit,
                    offset: offset,
                    startDate: startDate,
                    endDate: endDate,
                    sessionRating: sessionRating,
                    deviceId: deviceId,
                  ),
              'get_filtered_max_pull_sessions_failed');

  /// Runs a local read. An empty result before the first sync is "not
  /// downloaded yet", never "no sessions".
  Future<Either<Failure, List<MaxPullSessionEntity>>> _list(
    Future<List<MaxPullSessionModel>> Function() read,
    String failureCode,
  ) async {
    try {
      final rows = await read();
      if (rows.isEmpty && !syncStatus.hasSynced) {
        return const Left(LocalSyncStatus.notSyncedYet);
      }
      return Right(rows.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure('Failed to read max pull sessions: $e',
          failureCode));
    }
  }
}
