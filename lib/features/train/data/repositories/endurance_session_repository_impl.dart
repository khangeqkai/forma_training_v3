import 'package:flutter/foundation.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/endurance_session_entity.dart';
import '../../domain/repositories/endurance_session_repository.dart';
import '../datasources/endurance_session_remote_datasource.dart';
import '../datasources/endurance_session_local_datasource.dart';
import '../models/endurance_session_model.dart';

class EnduranceSessionRepositoryImpl implements EnduranceSessionRepository {
  final EnduranceSessionRemoteDataSource remoteDataSource;
  final EnduranceSessionLocalDataSource localDataSource;

  EnduranceSessionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, EnduranceSessionEntity>> createEnduranceSession(
      EnduranceSessionEntity session) async {
    try {
      debugPrint('🔍 [EnduranceRepository] Received entity with session_rating: "${session.sessionRating}" and notes: "${session.notes}"');
      final model = EnduranceSessionModelX.fromEntity(session);
      debugPrint('🔍 [EnduranceRepository] Converted to model with session_rating: "${model.sessionRating}" and notes: "${model.notes}"');
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createEnduranceSession(model);
      debugPrint('🔍 [EnduranceRepository] DataSource returned model with session_rating: "${result.sessionRating}" and notes: "${result.notes}"');
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create endurance session. Please try again.',
        'create_endurance_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceSessionEntity>> getEnduranceSession(
      String sessionId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getEnduranceSession(sessionId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getEnduranceSession(sessionId);
        // Store in local database for future use
        await localDataSource.createEnduranceSession(remoteResult);
        return Right(remoteResult.toEntity());
      } catch (remoteError) {
        // Remote failed, return not found
        return const Left(DatabaseFailure(
          'Endurance session not found.',
          'endurance_session_not_found',
        ));
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance session. Please try again.',
        'get_endurance_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessions(
      String userId) async {
    try {
      // Use local data source for offline-first approach
      final localSessions = await localDataSource.getEnduranceSessions(userId);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance sessions. Please try again.',
        'get_endurance_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getRecentEnduranceSessions(
      String userId, {int limit = 10}) async {
    try {
      // Use local data source for offline-first approach
      final localSessions = await localDataSource.getRecentEnduranceSessions(userId, limit: limit);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get recent endurance sessions. Please try again.',
        'get_recent_endurance_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceSessionEntity>> updateEnduranceSession(
      EnduranceSessionEntity session) async {
    try {
      final model = EnduranceSessionModelX.fromEntity(session);
      final result = await localDataSource.updateEnduranceSession(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update endurance session. Please try again.',
        'update_endurance_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEnduranceSession(String sessionId) async {
    try {
      await localDataSource.deleteEnduranceSession(sessionId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete endurance session. Please try again.',
        'delete_endurance_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDateRange(
      String userId, DateTime startDate, DateTime endDate) async {
    try {
      final localSessions = await localDataSource.getEnduranceSessionsByDateRange(userId, startDate, endDate);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance sessions by date range. Please try again.',
        'get_endurance_sessions_by_date_range_failed',
      ));
    }
  }

  @override
  Stream<List<EnduranceSessionEntity>> watchEnduranceSessions(String userId) {
    try {
      return localDataSource.watchEnduranceSessions(userId)
          .map((models) => models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Stream.error(const DatabaseFailure(
        'Failed to watch endurance sessions. Please try again.',
        'watch_endurance_sessions_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDevice(
      String userId, String deviceId) async {
    try {
      final localSessions = await localDataSource.getEnduranceSessionsByDevice(userId, deviceId);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance sessions by device. Please try again.',
        'get_endurance_sessions_by_device_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByDeviceAndDateRange(
      String userId, String deviceId, DateTime startDate, DateTime endDate) async {
    try {
      final localSessions = await localDataSource.getEnduranceSessionsByDeviceAndDateRange(
          userId, deviceId, startDate, endDate);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance sessions by device and date range. Please try again.',
        'get_endurance_sessions_by_device_date_range_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceSessionEntity>>> getEnduranceSessionsByProfile(
      String userId, String profileName) async {
    try {
      final localSessions = await localDataSource.getEnduranceSessionsByProfile(userId, profileName);
      return Right(localSessions.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance sessions by profile. Please try again.',
        'get_endurance_sessions_by_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceSessionStats>> getEnduranceSessionStats(
      String userId, {DateTime? startDate, DateTime? endDate}) async {
    try {
      final stats = await localDataSource.getEnduranceSessionStats(userId, startDate: startDate, endDate: endDate);
      return Right(stats);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance session statistics. Please try again.',
        'get_endurance_session_stats_failed',
      ));
    }
  }
}