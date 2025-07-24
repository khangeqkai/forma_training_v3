import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUsecase {
  final ProfileRepository repository;

  UpdateProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(
      UserProfileEntity profile) async {
    final result = await repository.updateProfile(profile);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (updatedProfile) {
        return Right(updatedProfile);
      },
    );
  }
}
