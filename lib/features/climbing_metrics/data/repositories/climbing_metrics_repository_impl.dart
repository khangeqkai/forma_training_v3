import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/climbing_metrics_entity.dart';
import '../../domain/repositories/climbing_metrics_repository.dart';
import '../datasources/climbing_metrics_remote_datasource.dart';
import '../datasources/climbing_metrics_local_datasource.dart';
import '../models/climbing_metrics_model.dart';

class ClimbingMetricsRepositoryImpl implements ClimbingMetricsRepository {
  final ClimbingMetricsRemoteDataSource remoteDataSource;
  final ClimbingMetricsLocalDataSource localDataSource;

  ClimbingMetricsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> createClimbingMetrics(
      ClimbingMetricsEntity metrics) async {
    try {
      final model = ClimbingMetricsModelX.fromEntity(metrics);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createClimbingMetrics(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create climbing metrics. Please try again.',
        'create_climbing_metrics_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> getClimbingMetrics(
      String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getClimbingMetrics(userId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source (e.g., after sign-in when local DB was cleared)
      try {
        final remoteResult = await remoteDataSource.getClimbingMetrics(userId);
        // Store in local database for future use using upsert to avoid conflicts
        await _upsertClimbingMetricsLocally(remoteResult);
        return Right(remoteResult.toEntity());
      } on NetworkFailure catch (networkFailure) {
        if (networkFailure.code == 'climbing_metrics_not_found') {
          // Continue to return metrics not found
        } else {
          // Continue to return metrics not found instead of throwing
        }
      } catch (e) {
        // Continue to return metrics not found instead of throwing
      }

      return const Left(NetworkFailure(
        'Climbing metrics not found. Please complete profile setup first.',
        'climbing_metrics_not_found',
      ));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get climbing metrics. Please try again.',
        'get_climbing_metrics_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> updateClimbingMetrics(
      ClimbingMetricsEntity metrics) async {
    try {
      final model = ClimbingMetricsModelX.fromEntity(metrics);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateClimbingMetrics(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update climbing metrics. Please try again.',
        'update_climbing_metrics_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteClimbingMetrics(String userId) async {
    try {
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      await localDataSource.deleteClimbingMetrics(userId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete climbing metrics. Please try again.',
        'delete_climbing_metrics_failed',
      ));
    }
  }

  /// Upsert climbing metrics locally to avoid conflicts when syncing from remote
  Future<void> _upsertClimbingMetricsLocally(
      ClimbingMetricsModel metrics) async {
    try {
      // Check if climbing metrics already exist locally
      final existing = await localDataSource.getClimbingMetrics(metrics.userId);

      if (existing != null) {
        // Metrics exist, update them
        await localDataSource.updateClimbingMetrics(metrics);
      } else {
        // Metrics don't exist, create them with the remote ID to avoid conflicts
        await localDataSource.createClimbingMetricsWithId(metrics);
      }
    } catch (e) {
      // Don't throw, as this is a local caching operation
    }
  }
}
