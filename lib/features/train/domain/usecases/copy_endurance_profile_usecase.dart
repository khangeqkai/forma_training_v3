import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';
import '../repositories/endurance_profile_repository.dart';

class CopyEnduranceProfileUsecase {
  final EnduranceProfileRepository repository;

  CopyEnduranceProfileUsecase(this.repository);

  Future<Either<Failure, EnduranceProfileEntity>> call(
      String profileId, String newName, String userId) async {
    final result = await repository.copyEnduranceProfile(profileId, newName, userId);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (copiedProfile) {
        return Right(copiedProfile);
      },
    );
  }
}