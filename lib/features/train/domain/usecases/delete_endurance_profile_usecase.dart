import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/endurance_profile_repository.dart';

class DeleteEnduranceProfileUsecase {
  final EnduranceProfileRepository repository;

  DeleteEnduranceProfileUsecase(this.repository);

  Future<Either<Failure, void>> call(String profileId) async {
    final result = await repository.deleteEnduranceProfile(profileId);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (_) {
        return const Right(null);
      },
    );
  }
}