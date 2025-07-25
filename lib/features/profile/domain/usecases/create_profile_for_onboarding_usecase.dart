import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

/// Use case for creating profile during onboarding flow.
/// This ensures immediate consistency with username availability checking
/// by using direct Supabase insertion instead of offline-first PowerSync.
class CreateProfileForOnboardingUsecase {
  final ProfileRepository repository;

  CreateProfileForOnboardingUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(
      UserProfileEntity profile) async {
    final result = await repository.createProfileForOnboarding(profile);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (createdProfile) {
        return Right(createdProfile);
      },
    );
  }
}