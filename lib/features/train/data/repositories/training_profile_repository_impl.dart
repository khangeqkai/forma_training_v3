import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/local_sync_status.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/training_profiles_read.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../datasources/training_profile_local_datasource.dart';
import '../models/training_profile_model.dart';

/// Training profiles, read from and written to the local database only.
/// PowerSync syncs them with the server; see [LocalSyncStatus].
class TrainingProfileRepositoryImpl implements TrainingProfileRepository {
  final TrainingProfileLocalDataSource localDataSource;
  final LocalSyncStatus syncStatus;

  TrainingProfileRepositoryImpl({
    required this.localDataSource,
    this.syncStatus = const LocalSyncStatus(),
  });

  @override
  Future<Either<Failure, TrainingProfileEntity>> createTrainingProfile(
      TrainingProfileEntity profile) async {
    try {
      final TrainingProfileModel model;
      try {
        model = TrainingProfileModelX.fromEntity(profile);
      } on ArgumentError catch (e) {
        return Left(ValidationFailure('${e.message}', 'invalid_workout'));
      }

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
  Future<Either<Failure, TrainingProfilesRead>> getUserTrainingProfiles(
      String userId) async {
    try {
      final local = await localDataSource.getUserTrainingProfiles(userId);
      final profiles = <TrainingProfileEntity>[];
      var unreadable = local.unreadable;
      for (final model in local.models) {
        try {
          profiles.add(model.toEntity());
        } on Object {
          unreadable++;
        }
      }
      // Before the first sync, empty means "not downloaded yet", not "none".
      if (profiles.isEmpty && unreadable == 0 && !syncStatus.hasSynced) {
        return const Left(LocalSyncStatus.notSyncedYet);
      }
      return Right(TrainingProfilesRead(
        profiles: profiles,
        unreadableCount: unreadable,
      ));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to get training profiles: $e',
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
      final localResult = await localDataSource.getTrainingProfile(profileId);
      if (localResult != null) return Right(localResult.toEntity());
      if (!syncStatus.hasSynced) return const Left(LocalSyncStatus.notSyncedYet);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to get training profile: $e',
        'get_training_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, TrainingProfileEntity>> updateTrainingProfile(
      TrainingProfileEntity profile) async {
    try {
      final TrainingProfileModel model;
      try {
        model = TrainingProfileModelX.fromEntity(profile);
      } on ArgumentError catch (e) {
        return Left(ValidationFailure('${e.message}', 'invalid_workout'));
      }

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
