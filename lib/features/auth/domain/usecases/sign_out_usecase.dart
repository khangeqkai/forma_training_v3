import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SignOutUsecase {
  const SignOutUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call() async {
    LoggerService.info('SignOutUsecase: Attempting to sign out user');
    return await _repository.signOut();
  }
}