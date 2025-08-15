import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';
import '../repositories/endurance_profile_repository.dart';

class GetEnduranceProfilesUsecase {
  final EnduranceProfileRepository repository;

  GetEnduranceProfilesUsecase(this.repository);

  Future<Either<Failure, List<EnduranceProfileEntity>>> call(String userId) async {
    final result = await repository.getEnduranceProfiles(userId);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (profiles) {
        return Right(profiles);
      },
    );
  }
}