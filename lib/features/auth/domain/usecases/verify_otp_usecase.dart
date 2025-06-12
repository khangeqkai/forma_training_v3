import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  const VerifyOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, UserEntity>> call(String email, String otp) async {
    LoggerService.info('VerifyOtpUsecase: Attempting to verify OTP for $email');
    return await _repository.verifyOtp(email, otp);
  }
}