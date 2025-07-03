import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUsecase {
  GetCurrentUserUsecase(this._repository);
  
  final AuthRepository _repository;
  
  Future<Either<Failure, UserEntity?>> call() async {
    LoggerService.logSystemAction(
      action: 'get_current_user',
      feature: 'auth',
      result: 'initiated',
    );

    final result = await _repository.getCurrentUser();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'get_current_user',
          feature: 'auth',
          errorMessage: 'Failed to get current user',
          error: failure,
          context: {'error_code': failure.code, 'error_message': failure.message},
        );
        return Left(failure);
      },
      (user) {
        LoggerService.logSystemAction(
          action: 'get_current_user',
          feature: 'auth',
          result: user != null ? 'success' : 'no_user',
          context: user != null ? {'user_id': user.id, 'user_email': user.email} : null,
        );
        return Right(user);
      },
    );
  }
}