import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/repositories/endurance_profile_repository.dart';
import '../datasources/endurance_profile_remote_datasource.dart';
import '../datasources/endurance_profile_local_datasource.dart';
import '../datasources/endurance_profile_order_datasource.dart';
import '../models/endurance_profile_model.dart';

class EnduranceProfileRepositoryImpl implements EnduranceProfileRepository {
  final EnduranceProfileRemoteDataSource remoteDataSource;
  final EnduranceProfileLocalDataSource localDataSource;

  EnduranceProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, EnduranceProfileEntity>> createEnduranceProfile(
      EnduranceProfileEntity profile, String userId) async {
    try {
      final model = EnduranceProfileModelX.fromEntity(profile, userId);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createEnduranceProfile(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create endurance profile. Please try again.',
        'create_endurance_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceProfileEntity?>> getEnduranceProfile(
      String profileId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getEnduranceProfile(profileId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getEnduranceProfile(profileId);
        if (remoteResult != null) {
          // Store in local database for future use
          await _upsertEnduranceProfileLocally(remoteResult);
          return Right(remoteResult.toEntity());
        }
      } on NetworkFailure catch (networkFailure) {
        if (networkFailure.code == 'endurance_profile_not_found') {
          // Continue to return profile not found
        } else {
          // Continue to return profile not found instead of throwing
        }
      } catch (e) {
        // Continue to return profile not found instead of throwing
      }

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance profile. Please try again.',
        'get_endurance_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceProfileEntity>>> getEnduranceProfiles(
      String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResults = await localDataSource.getEnduranceProfiles(userId);
      if (localResults.isNotEmpty) {
        return Right(localResults.map((model) => model.toEntity()).toList());
      }

      // If no local results, try remote data source
      try {
        final remoteResults = await remoteDataSource.getEnduranceProfiles(userId);
        // Store in local database for future use
        for (final profile in remoteResults) {
          await _upsertEnduranceProfileLocally(profile);
        }
        return Right(remoteResults.map((model) => model.toEntity()).toList());
      } on NetworkFailure {
        // Return empty list if network fails but local is empty
        return const Right([]);
      } catch (e) {
        // Return empty list if remote fails but local is empty
        return const Right([]);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get endurance profiles. Please try again.',
        'get_endurance_profiles_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceProfileEntity>> updateEnduranceProfile(
      EnduranceProfileEntity profile, String userId) async {
    try {
      final model = EnduranceProfileModelX.fromEntity(profile, userId);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateEnduranceProfile(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update endurance profile. Please try again.',
        'update_endurance_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEnduranceProfile(String profileId) async {
    try {
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      await localDataSource.deleteEnduranceProfile(profileId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete endurance profile. Please try again.',
        'delete_endurance_profile_failed',
      ));
    }
  }

  @override
  Stream<List<EnduranceProfileEntity>> watchEnduranceProfiles(String userId) {
    return localDataSource
        .watchEnduranceProfiles(userId)
        .map((models) => models.map((model) => model.toEntity()).toList());
  }

  @override
  Future<Either<Failure, void>> updateProfilesDeviceReference(
      String userId, String deviceId, String? newDeviceId) async {
    try {
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      await localDataSource.updateProfilesDeviceReference(userId, deviceId, newDeviceId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update profile device references. Please try again.',
        'update_profile_device_references_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceProfileEntity>>> getProfilesByDeviceId(
      String userId, String deviceId) async {
    try {
      // Use local data source for offline-first approach
      final localResults = await localDataSource.getProfilesByDeviceId(userId, deviceId);
      return Right(localResults.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get profiles by device ID. Please try again.',
        'get_profiles_by_device_id_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> saveProfileOrder(String userId, List<String> profileIds) async {
    try {
      await EnduranceProfileOrderDataSource.setEnduranceProfileOrder(userId, profileIds);
      return const Right(null);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to save profile order. Please try again.',
        'save_profile_order_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<String>?>> getProfileOrder(String userId) async {
    try {
      final order = await EnduranceProfileOrderDataSource.getEnduranceProfileOrder(userId);
      return Right(order);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get profile order. Please try again.',
        'get_profile_order_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> clearProfileOrder(String userId) async {
    try {
      await EnduranceProfileOrderDataSource.clearEnduranceProfileOrder(userId);
      return const Right(null);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to clear profile order. Please try again.',
        'clear_profile_order_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, bool>> hasCustomProfileOrder(String userId) async {
    try {
      final hasCustom = await EnduranceProfileOrderDataSource.hasCustomOrder(userId);
      return Right(hasCustom);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to check custom profile order. Please try again.',
        'has_custom_profile_order_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, EnduranceProfileEntity>> copyEnduranceProfile(
      String profileId, String newName, String userId) async {
    try {
      // First get the profile to copy
      final profileResult = await getEnduranceProfile(profileId);

      return profileResult.fold(
        (failure) => Left(failure),
        (originalProfile) {
          if (originalProfile == null) {
            return const Left(DatabaseFailure(
              'Profile not found',
              'profile_not_found',
            ));
          }

          // Create new profile with new name, new ID, and isDefault: false
          final newProfile = originalProfile.copyWith(
            id: _generateUniqueId(),
            name: newName,
            isDefault: false,
            userId: userId,
          );

          // Create the new profile
          return createEnduranceProfile(newProfile, userId);
        },
      );
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to copy profile. Please try again.',
        'copy_profile_failed',
      ));
    }
  }

  String _generateUniqueId() {
    // Generate a unique ID using timestamp
    final now = DateTime.now();
    return 'profile_${now.millisecondsSinceEpoch}_${now.microsecond}';
  }

  /// Upsert endurance profile locally to avoid conflicts when syncing from remote
  Future<void> _upsertEnduranceProfileLocally(EnduranceProfileModel profile) async {
    try {
      // Check if profile already exists locally
      final existing = await localDataSource.getEnduranceProfile(profile.id);

      if (existing != null) {
        // Profile exists, update it
        await localDataSource.updateEnduranceProfile(profile);
      } else {
        // Profile doesn't exist, create it with the remote ID to avoid conflicts
        await localDataSource.createEnduranceProfileWithId(profile);
      }
    } catch (e) {
      // Don't throw, as this is a local caching operation
    }
  }
}