import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';
import '../repositories/endurance_profile_repository.dart';

class CreateEnduranceProfileUsecase {
  final EnduranceProfileRepository repository;

  CreateEnduranceProfileUsecase(this.repository);

  Future<Either<Failure, EnduranceProfileEntity>> call(
      EnduranceProfileEntity profile, String userId) async {
    final result = await repository.createEnduranceProfile(profile, userId);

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