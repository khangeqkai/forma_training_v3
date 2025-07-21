import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SignOutUsecase {
  const SignOutUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call() async {
    final result = await _repository.signOut();
    
    return result.fold(
      (failure) => Left(failure),
      (success) => Right(success),
    );
  }
}