import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';
import '../repositories/endurance_profile_repository.dart';

class UpdateEnduranceProfileUsecase {
  final EnduranceProfileRepository repository;

  UpdateEnduranceProfileUsecase(this.repository);

  Future<Either<Failure, EnduranceProfileEntity>> call(
      EnduranceProfileEntity profile, String userId) async {
    final result = await repository.updateEnduranceProfile(profile, userId);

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