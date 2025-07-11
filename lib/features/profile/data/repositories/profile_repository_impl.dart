import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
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
  Future<Either<Failure, UserProfileEntity>> createProfile(UserProfileEntity profile) async {
    try {
      LoggerService.info('ProfileRepository: Creating profile for user ${profile.userId}');
      final model = UserProfileModelX.fromEntity(profile);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createProfile(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      LoggerService.warning('ProfileRepository: Failed to create profile - ${failure.message}');
      return Left(failure);
    } catch (e) {
      LoggerService.error('ProfileRepository: Unexpected error creating profile - $e');
      return const Left(DatabaseFailure(
        'Failed to create profile. Please try again.',
        'create_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile(String userId) async {
    try {
      LoggerService.info('ProfileRepository: Getting profile for user $userId');
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getProfile(userId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }
      
      // If not found locally, try remote data source (e.g., after sign-in when local DB was cleared)
      LoggerService.info('ProfileRepository: Profile not found locally, trying remote source for user $userId');
      try {
        final remoteResult = await remoteDataSource.getProfile(userId);
        // Store in local database for future use using upsert to avoid conflicts
        await _upsertProfileLocally(remoteResult);
        return Right(remoteResult.toEntity());
      } on NetworkFailure catch (networkFailure) {
        if (networkFailure.code == 'profile_not_found') {
          LoggerService.info('ProfileRepository: Profile not found on remote source either for user $userId');
          // Continue to return profile not found
        } else {
          LoggerService.warning('ProfileRepository: Network error getting profile from remote source - ${networkFailure.message}');
          // Continue to return profile not found instead of throwing
        }
      } catch (e) {
        LoggerService.warning('ProfileRepository: Failed to get profile from remote source - $e');
        // Continue to return profile not found instead of throwing
      }
      
      LoggerService.info('ProfileRepository: No profile found for user $userId');
      return const Left(NetworkFailure(
        'Profile not found. Please complete onboarding first.',
        'profile_not_found',
      ));
    } on Failure catch (failure) {
      LoggerService.warning('ProfileRepository: Failed to get profile - ${failure.message}');
      return Left(failure);
    } catch (e) {
      LoggerService.error('ProfileRepository: Unexpected error getting profile - $e');
      return const Left(DatabaseFailure(
        'Failed to get profile. Please try again.',
        'get_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> updateProfile(UserProfileEntity profile) async {
    try {
      LoggerService.info('ProfileRepository: Updating profile for user ${profile.userId}');
      final model = UserProfileModelX.fromEntity(profile);
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateProfile(model);
      return Right(result.toEntity());
    } on Failure catch (failure) {
      LoggerService.warning('ProfileRepository: Failed to update profile - ${failure.message}');
      return Left(failure);
    } catch (e) {
      LoggerService.error('ProfileRepository: Unexpected error updating profile - $e');
      return const Left(DatabaseFailure(
        'Failed to update profile. Please try again.',
        'update_profile_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, bool>> checkOnboardingComplete(String userId) async {
    try {
      LoggerService.info('ProfileRepository: Checking onboarding status for user $userId');
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.checkOnboardingComplete(userId);
      if (localResult) {
        return Right(localResult);
      }
      
      // If not found locally, try to get full profile from remote source
      LoggerService.info('ProfileRepository: Profile not found locally, checking remote source for user $userId');
      try {
        final remoteResult = await remoteDataSource.getProfile(userId);
        // Store in local database for future use using upsert to avoid conflicts
        await _upsertProfileLocally(remoteResult);
        return Right(remoteResult.onboardComplete);
      } on NetworkFailure catch (networkFailure) {
        if (networkFailure.code == 'profile_not_found') {
          LoggerService.info('ProfileRepository: Profile not found on remote source either for user $userId');
          // Continue to return false
        } else {
          LoggerService.warning('ProfileRepository: Network error checking onboarding status from remote source - ${networkFailure.message}');
          // Continue to return false instead of throwing
        }
      } catch (e) {
        LoggerService.warning('ProfileRepository: Failed to check onboarding status from remote source - $e');
        // Continue to return false instead of throwing
      }
      
      return const Right(false);
    } on Failure catch (failure) {
      LoggerService.warning('ProfileRepository: Failed to check onboarding status - ${failure.message}');
      return Left(failure);
    } catch (e) {
      LoggerService.error('ProfileRepository: Unexpected error checking onboarding status - $e');
      return const Left(DatabaseFailure(
        'Failed to check onboarding status. Please try again.',
        'check_onboarding_failed',
      ));
    }
  }

  /// Upsert profile locally to avoid conflicts when syncing from remote
  Future<void> _upsertProfileLocally(UserProfileModel profile) async {
    try {
      LoggerService.info('ProfileRepository: Upserting profile locally for user ${profile.userId}');
      
      // Check if profile already exists locally
      final existing = await localDataSource.getProfile(profile.userId);
      
      if (existing != null) {
        // Profile exists, update it
        await localDataSource.updateProfile(profile);
        LoggerService.info('ProfileRepository: Updated existing local profile for user ${profile.userId}');
      } else {
        // Profile doesn't exist, create it with the remote ID to avoid conflicts
        await localDataSource.createProfileWithId(profile);
        LoggerService.info('ProfileRepository: Created new local profile with remote ID for user ${profile.userId}');
      }
    } catch (e) {
      LoggerService.warning('ProfileRepository: Failed to upsert profile locally - $e');
      // Don't throw, as this is a local caching operation
    }
  }
}