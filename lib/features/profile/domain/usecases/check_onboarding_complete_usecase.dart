import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/profile_repository.dart';

class CheckOnboardingCompleteUsecase {
  final ProfileRepository repository;

  CheckOnboardingCompleteUsecase(this.repository);

  Future<Either<Failure, bool>> call(String userId) async {
    return await repository.checkOnboardingComplete(userId);
  }
}