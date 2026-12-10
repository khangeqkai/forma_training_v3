import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_picture_storage_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;
  final ProfilePictureStorageDataSource storageDataSource;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.storageDataSource,
  });

  @override
  Future<Either<Failure, UserProfileEntity>> createProfile(
      UserProfileEntity profile) async {
    try {
      final model = UserProfileModelX.fromEntity(profile);

      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createProfile(model);

      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create profile. Please try again.',
        'create_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> createProfileForOnboarding(
      UserProfileEntity profile) async {
    try {
      final model = UserProfileModelX.fromEntity(profile);

      // Use remote data source for direct Supabase insertion during onboarding
      // This ensures immediate consistency with username availability checking
      // PowerSync will sync the data down afterwards
      final result = await remoteDataSource.createProfile(model);

      // Cache locally using upsert to avoid conflicts when PowerSync syncs
      await _upsertProfileLocally(result);

      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create profile. Please try again.',
        'create_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> finishOnboarding(
      UserProfileEntity profile) async {
    try {
      // On the server first, like the insert: a username clash is reported
      // now, not later by the upload
      final result = await remoteDataSource
          .updateProfile(UserProfileModelX.fromEntity(profile));
      await _upsertProfileLocally(result);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to finish setting up your profile: $e',
        'finish_onboarding_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile(String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getProfile(userId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source (e.g., after sign-in when local DB was cleared)
      try {
        final remoteResult = await remoteDataSource.getProfile(userId);
        // Store in local database for future use using upsert to avoid conflicts
        await _upsertProfileLocally(remoteResult);
        return Right(remoteResult.toEntity());
      } on NetworkFailure catch (networkFailure) {
        // Only a confirmed "no row" means the profile does not exist. Any
        // other failure (offline, timeout, server error) is reported as is,
        // so an outage is never mistaken for a missing profile.
        if (networkFailure.code == 'profile_not_found') {
          return const Left(NetworkFailure(
            'Profile not found. Please complete onboarding first.',
            'profile_not_found',
          ));
        }
        return Left(networkFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get profile. Please try again.',
        'get_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> updateProfile(
      UserProfileEntity profile) async {
    try {
      final model = UserProfileModelX.fromEntity(profile);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateProfile(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update profile. Please try again.',
        'update_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, bool>> checkOnboardingComplete(String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.checkOnboardingComplete(userId);
      if (localResult) {
        return Right(localResult);
      }

      // If not found locally, try to get full profile from remote source
      try {
        final remoteResult = await remoteDataSource.getProfile(userId);
        // Store in local database for future use using upsert to avoid conflicts
        await _upsertProfileLocally(remoteResult);
        return Right(remoteResult.onboardComplete);
      } on NetworkFailure catch (networkFailure) {
        // Only a confirmed "no row" means the user has not onboarded. Any
        // other failure must not send an existing user back to onboarding.
        if (networkFailure.code == 'profile_not_found') {
          return const Right(false);
        }
        return Left(networkFailure);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to check onboarding status. Please try again.',
        'check_onboarding_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, bool>> checkUsernameAvailability(
      String username) async {
    try {
      // Use remote data source to check username availability
      // This must be real-time checked against the server
      final isAvailable =
          await remoteDataSource.checkUsernameAvailability(username);
      return Right(isAvailable);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(NetworkFailure(
        'Failed to check username availability. Please try again.',
        'check_username_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> uploadProfilePicture({
    required String userId,
    required XFile imageFile,
  }) async {
    try {
      // Get current profile to get existing image URL
      final profileResult = await getProfile(userId);
      UserProfileEntity? currentProfile;

      profileResult.fold(
        (failure) => null,
        (profile) => currentProfile = profile,
      );

      if (currentProfile == null) {
        return const Left(ProfileFailure(
          'Profile not found. Please complete onboarding first.',
          'profile_not_found',
        ));
      }

      // Clear old profile picture from cache before uploading new one
      if (currentProfile!.profilePictureUrl != null) {
        try {
          await CachedNetworkImage.evictFromCache(
              currentProfile!.profilePictureUrl!);
        } catch (e) {
          // Continue even if cache clearing fails - not critical
        }
      }

      // Upload new profile picture (will automatically overwrite the old one)
      final newImageUrl = await storageDataSource.uploadProfilePicture(
        userId: userId,
        imageFile: imageFile,
      );

      // No need to delete old image anymore - it's automatically overwritten
      // since we use a fixed filename per user

      // Update profile with new image URL
      final updatedProfile = currentProfile!.copyWith(
        profilePictureUrl: newImageUrl,
        updatedAt: DateTime.now(),
      );

      return await updateProfile(updatedProfile);
    } on StorageFailure catch (failure) {
      return Left(failure);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(StorageFailure(
        'Failed to upload profile picture: ${e.toString()}',
        'upload_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> deleteProfilePicture({
    required String userId,
    required String? currentImageUrl,
  }) async {
    try {
      // Get current profile
      final profileResult = await getProfile(userId);
      UserProfileEntity? currentProfile;

      profileResult.fold(
        (failure) => null,
        (profile) => currentProfile = profile,
      );

      if (currentProfile == null) {
        return const Left(ProfileFailure(
          'Profile not found. Please complete onboarding first.',
          'profile_not_found',
        ));
      }

      // Clear profile picture from cache before deleting
      if (currentImageUrl != null) {
        try {
          await CachedNetworkImage.evictFromCache(currentImageUrl);
        } catch (e) {
          // Continue even if cache clearing fails - not critical
        }

        // Delete profile picture from storage
        await storageDataSource.deleteProfilePicture(currentImageUrl);
      }

      // Update profile to remove image URL
      final updatedProfile = currentProfile!.copyWith(
        profilePictureUrl: null,
        updatedAt: DateTime.now(),
      );

      return await updateProfile(updatedProfile);
    } on StorageFailure catch (failure) {
      return Left(failure);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(StorageFailure(
        'Failed to delete profile picture: ${e.toString()}',
        'delete_failed',
      ));
    }
  }

  /// Mirror a profile read from or written to the server into the local
  /// database, under the server's id. Throws when it can't: later local
  /// reads and updates depend on it.
  Future<void> _upsertProfileLocally(UserProfileModel profile) async {
    try {
      final existing = await localDataSource.getProfile(profile.userId);
      if (existing != null) {
        await localDataSource.updateProfile(profile);
      } else {
        await localDataSource.createProfileWithId(profile);
      }
    } catch (e) {
      throw DatabaseFailure(
        'Your profile was saved but could not be stored on this device: $e',
        'profile_local_copy_failed',
      );
    }
  }
}
