import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SignOutUsecase {
  const SignOutUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call() async {
    LoggerService.logSystemAction(
      action: 'sign_out',
      feature: 'auth',
      result: 'initiated',
    );

    final result = await _repository.signOut();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'sign_out',
          feature: 'auth',
          errorMessage: 'Failed to sign out user',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (success) {
        LoggerService.logBusinessEvent(
          event: 'user_signed_out',
          feature: 'auth',
          result: 'success',
        );
        
        // Clear correlation ID and session context on sign out
        LoggerService.clearCorrelationId();
        LoggerService.clearSessionContext();
        
        return Right(success);
      },
    );
  }
}