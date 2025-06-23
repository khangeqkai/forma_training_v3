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
      // Use local data source for offline-first approach
      final result = await localDataSource.getProfile(userId);
      if (result == null) {
        LoggerService.info('ProfileRepository: No profile found for user $userId');
        return const Left(NetworkFailure(
          'Profile not found. Please complete onboarding first.',
          'profile_not_found',
        ));
      }
      return Right(result.toEntity());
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
      // Use local data source for offline-first approach
      final result = await localDataSource.checkOnboardingComplete(userId);
      return Right(result);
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
}