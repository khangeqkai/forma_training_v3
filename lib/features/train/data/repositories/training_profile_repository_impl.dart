import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../datasources/training_profile_remote_datasource.dart';
import '../datasources/training_profile_local_datasource.dart';
import '../models/training_profile_model.dart';

class TrainingProfileRepositoryImpl implements TrainingProfileRepository {
  final TrainingProfileRemoteDataSource remoteDataSource;
  final TrainingProfileLocalDataSource localDataSource;

  TrainingProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, TrainingProfileEntity>> createTrainingProfile(
      TrainingProfileEntity profile) async {
    try {
      final model = TrainingProfileModelX.fromEntity(profile);

      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createTrainingProfile(model);

      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create training profile. Please try again.',
        'create_training_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<TrainingProfileEntity>>> getUserTrainingProfiles(
      String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getUserTrainingProfiles(userId);
      if (localResult.isNotEmpty) {
        return Right(localResult.map((model) => model.toEntity()).toList());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getUserTrainingProfiles(userId);

        // Store in local database for future use
        for (final profile in remoteResult) {
          try {
            await localDataSource.createTrainingProfile(profile);
          } catch (e) {
            // Continue if individual profile fails to save locally
          }
        }

        return Right(remoteResult.map((model) => model.toEntity()).toList());
      } on Failure catch (remoteFailure) {
        // Nothing stored locally and the server can't be reached: whether the
        // user has profiles is unknown, so report it, never "none".
        return Left(remoteFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get training profiles. Please try again.',
        'get_user_training_profiles_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTrainingProfile(String profileId) async {
    try {
      // Delete the profile locally
      // PowerSync will handle syncing to remote automatically
      await localDataSource.deleteTrainingProfile(profileId);

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete training profile. Please try again.',
        'delete_training_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, TrainingProfileEntity?>> getTrainingProfile(
      String profileId) async {
    try {
      // Try local data source first
      final localResult = await localDataSource.getTrainingProfile(profileId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getTrainingProfile(profileId);
        if (remoteResult != null) {
          // Store in local database for future use
          try {
            await localDataSource.createTrainingProfile(remoteResult);
          } catch (e) {
            // Continue if save to local fails
          }
          return Right(remoteResult.toEntity());
        }
      } catch (e) {
        // Continue if remote fails
      }

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get training profile. Please try again.',
        'get_training_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, TrainingProfileEntity>> updateTrainingProfile(
      TrainingProfileEntity profile) async {
    try {
      final model = TrainingProfileModelX.fromEntity(profile);

      // Update locally first
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateTrainingProfile(model);

      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update training profile. Please try again.',
        'update_training_profile_failed',
      ));
    }
  }
}
