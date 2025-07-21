import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileUsecase {
  final ProfileRepository repository;

  GetProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(String userId) async {
    final result = await repository.getProfile(userId);
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (profile) {
        return Right(profile);
      },
    );
  }
}