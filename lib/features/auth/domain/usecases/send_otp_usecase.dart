import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SendOtpUsecase {
  const SendOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call(String email) async {
    LoggerService.info('SendOtpUsecase: Attempting to send OTP to $email');
    return await _repository.sendOtp(email);
  }
}