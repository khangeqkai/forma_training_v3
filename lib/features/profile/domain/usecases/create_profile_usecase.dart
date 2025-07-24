import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class CreateProfileUsecase {
  final ProfileRepository repository;

  CreateProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(
      UserProfileEntity profile) async {
    final result = await repository.createProfile(profile);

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
