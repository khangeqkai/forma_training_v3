import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUsecase {
  GetCurrentUserUsecase(this._repository);
  
  final AuthRepository _repository;
  
  Future<Either<Failure, UserEntity?>> call() async {
    final result = await _repository.getCurrentUser();
    
    return result.fold(
      (failure) => Left(failure),
      (user) => Right(user),
    );
  }
}