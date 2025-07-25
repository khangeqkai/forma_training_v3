import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserProfileEntity>> createProfile(
      UserProfileEntity profile);
  Future<Either<Failure, UserProfileEntity>> getProfile(String userId);
  Future<Either<Failure, UserProfileEntity>> updateProfile(
      UserProfileEntity profile);
  Future<Either<Failure, bool>> checkOnboardingComplete(String userId);
  Future<Either<Failure, bool>> checkUsernameAvailability(String username);
}
