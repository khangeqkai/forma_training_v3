import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, UserProfileEntity>> createProfile(
      UserProfileEntity profile) async {
    try {
      print('🐛 [DEBUG] Repository received profile entity username: "${profile.username}"');
      
      final model = UserProfileModelX.fromEntity(profile);
      print('🐛 [DEBUG] Repository created model username: "${model.username}"');
      
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createProfile(model);
      print('🐛 [DEBUG] Repository result username: "${result.username}"');
      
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
      print('🐛 [DEBUG] Repository creating profile for onboarding: "${profile.username}"');
      
      final model = UserProfileModelX.fromEntity(profile);
      print('🐛 [DEBUG] Repository created model for onboarding: "${model.username}"');
      
      // Use remote data source for direct Supabase insertion during onboarding
      // This ensures immediate consistency with username availability checking
      // PowerSync will sync the data down afterwards
      final result = await remoteDataSource.createProfile(model);
      print('🐛 [DEBUG] Repository onboarding result username: "${result.username}"');
      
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
        if (networkFailure.code == 'profile_not_found') {
          // Continue to return profile not found
        } else {
          // Continue to return profile not found instead of throwing
        }
      } catch (e) {
        // Continue to return profile not found instead of throwing
      }

      return const Left(NetworkFailure(
        'Profile not found. Please complete onboarding first.',
        'profile_not_found',
      ));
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
        if (networkFailure.code == 'profile_not_found') {
          // Continue to return false
        } else {
          // Continue to return false instead of throwing
        }
      } catch (e) {
        // Continue to return false instead of throwing
      }

      return const Right(false);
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
  Future<Either<Failure, bool>> checkUsernameAvailability(String username) async {
    try {
      // Use remote data source to check username availability
      // This must be real-time checked against the server
      final isAvailable = await remoteDataSource.checkUsernameAvailability(username);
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

  /// Upsert profile locally to avoid conflicts when syncing from remote
  Future<void> _upsertProfileLocally(UserProfileModel profile) async {
    try {
      // Check if profile already exists locally
      final existing = await localDataSource.getProfile(profile.userId);

      if (existing != null) {
        // Profile exists, update it
        await localDataSource.updateProfile(profile);
      } else {
        // Profile doesn't exist, create it with the remote ID to avoid conflicts
        await localDataSource.createProfileWithId(profile);
      }
    } catch (e) {
      // Don't throw, as this is a local caching operation
    }
  }
}
