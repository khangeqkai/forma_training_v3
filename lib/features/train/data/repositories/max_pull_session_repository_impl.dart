import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/max_pull_test_entity.dart';
import '../../domain/repositories/max_pull_session_repository.dart';
import '../datasources/max_pull_session_remote_datasource.dart';
import '../datasources/max_pull_session_local_datasource.dart';
import '../models/max_pull_session_model.dart';

class MaxPullSessionRepositoryImpl implements MaxPullSessionRepository {
  final MaxPullSessionRemoteDataSource remoteDataSource;
  final MaxPullSessionLocalDataSource localDataSource;

  MaxPullSessionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, MaxPullSessionEntity>> createMaxPullSession(
      MaxPullSessionEntity session) async {
    try {
      final model = MaxPullSessionModelX.fromEntity(session);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createMaxPullSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create max pull session. Please try again.',
        'create_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, MaxPullSessionEntity>> getMaxPullSession(
      String sessionId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getMaxPullSession(sessionId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult =
            await remoteDataSource.getMaxPullSession(sessionId);
        // Store in local database for future use
        await _upsertMaxPullSessionLocally(remoteResult);
        return Right(remoteResult.toEntity());
      } on NetworkFailure catch (networkFailure) {
        if (networkFailure.code == 'max_pull_session_not_found') {
          // Continue to return session not found
        } else {
          // Continue to return session not found instead of throwing
        }
      } catch (e) {
        // Continue to return session not found instead of throwing
      }

      return const Left(NetworkFailure(
        'Max pull session not found.',
        'max_pull_session_not_found',
      ));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get max pull session. Please try again.',
        'get_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>> getMaxPullSessions(
      String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResults = await localDataSource.getMaxPullSessions(userId);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults = await remoteDataSource.getMaxPullSessions(userId);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get max pull sessions. Please try again.',
        'get_max_pull_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>> getRecentMaxPullSessions(
      String userId,
      {int limit = 10}) async {
    try {
      // Try local data source first for offline-first approach
      final localResults =
          await localDataSource.getRecentMaxPullSessions(userId, limit);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults =
            await remoteDataSource.getRecentMaxPullSessions(userId, limit);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get recent max pull sessions. Please try again.',
        'get_recent_max_pull_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getPaginatedMaxPullSessions(String userId,
          {int limit = 20, int offset = 0}) async {
    try {
      // Try local data source first for offline-first approach
      final localResults = await localDataSource.getPaginatedMaxPullSessions(
          userId, limit, offset);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults = await remoteDataSource
            .getPaginatedMaxPullSessions(userId, limit, offset);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get paginated max pull sessions. Please try again.',
        'get_paginated_max_pull_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, MaxPullSessionEntity>> updateMaxPullSession(
      MaxPullSessionEntity session) async {
    try {
      final model = MaxPullSessionModelX.fromEntity(session);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateMaxPullSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update max pull session. Please try again.',
        'update_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMaxPullSession(String sessionId) async {
    try {
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      await localDataSource.deleteMaxPullSession(sessionId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete max pull session. Please try again.',
        'delete_max_pull_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDateRange(
          String userId, DateTime startDate, DateTime endDate) async {
    try {
      // Try local data source first for offline-first approach
      final localResults = await localDataSource.getMaxPullSessionsByDateRange(
          userId, startDate, endDate);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults = await remoteDataSource
            .getMaxPullSessionsByDateRange(userId, startDate, endDate);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get max pull sessions by date range. Please try again.',
        'get_max_pull_sessions_by_date_range_failed',
      ));
    }
  }

  @override
  Stream<List<MaxPullSessionEntity>> watchMaxPullSessions(String userId) {
    return localDataSource
        .watchMaxPullSessions(userId)
        .map((models) => models.map((model) => model.toEntity()).toList());
  }

  @override
  Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
      String userId, String deviceId) {
    return localDataSource.watchMaxPullTestsByDevice(userId, deviceId);
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDevice(String userId, String deviceId) async {
    try {
      // Try local data source first for offline-first approach
      final localResults =
          await localDataSource.getMaxPullSessionsByDevice(userId, deviceId);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults =
            await remoteDataSource.getMaxPullSessionsByDevice(userId, deviceId);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get max pull sessions by device. Please try again.',
        'get_max_pull_sessions_by_device_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<MaxPullSessionEntity>>>
      getMaxPullSessionsByDeviceAndDateRange(String userId, String deviceId,
          DateTime startDate, DateTime endDate) async {
    try {
      // Try local data source first for offline-first approach
      final localResults =
          await localDataSource.getMaxPullSessionsByDeviceAndDateRange(
              userId, deviceId, startDate, endDate);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults =
            await remoteDataSource.getMaxPullSessionsByDeviceAndDateRange(
                userId, deviceId, startDate, endDate);
        // Store in local database for future use
        for (final session in remoteResults) {
          await _upsertMaxPullSessionLocally(session);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        return _emptyIfStoredLocally(userId, remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get max pull sessions by device and date range. Please try again.',
        'get_max_pull_sessions_by_device_and_date_range_failed',
      ));
    }
  }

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
  }) async {
    try {
      // Try local data source first for offline-first approach
      final localResults = await localDataSource.getFilteredMaxPullSessions(
        userId,
        limit: limit,
        offset: offset,
        startDate: startDate,
        endDate: endDate,
        sessionRating: sessionRating,
        deviceId: deviceId,
      );

      // For pagination, we return the local results even if empty
      // since we want to maintain pagination consistency
      return Right(localResults.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get filtered max pull sessions. Please try again.',
        'get_filtered_max_pull_sessions_failed',
      ));
    }
  }

  /// The server could not be reached for a query that found nothing locally.
  /// If this user's sessions are already stored locally, the local copy is
  /// synced and "no sessions" is the true answer (e.g. an empty date range).
  /// If nothing is stored yet (fresh install or browser before the first
  /// sync), the answer is unknown: report the failure, never claim "no data".
  Future<Either<Failure, List<MaxPullSessionEntity>>> _emptyIfStoredLocally(
      String userId, Failure remoteFailure) async {
    final stored = await localDataSource.getRecentMaxPullSessions(userId, 1);
    return stored.isEmpty ? Left(remoteFailure) : const Right([]);
  }

  /// Upsert max pull session locally to avoid conflicts when syncing from remote
  Future<void> _upsertMaxPullSessionLocally(MaxPullSessionModel session) async {
    try {
      // Check if session already exists locally
      final existing = await localDataSource.getMaxPullSession(session.id);

      if (existing != null) {
        // Session exists, update it
        await localDataSource.updateMaxPullSession(session);
      } else {
        // Session doesn't exist, create it with the remote ID to avoid conflicts
        await localDataSource.createMaxPullSessionWithId(session);
      }
    } catch (e) {
      // Don't throw, as this is a local caching operation
    }
  }
}
