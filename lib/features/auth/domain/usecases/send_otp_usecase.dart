import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SendOtpUsecase {
  const SendOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call(String email) async {
    final stopwatch = LoggerService.startPerformanceTracking('send_otp_request', feature: 'auth');
    
    LoggerService.logSystemAction(
      action: 'send_otp_request',
      feature: 'auth',
      context: {'email': _sanitizeEmail(email)},
      result: 'initiated',
    );

    final result = await _repository.sendOtp(email);
    
    return result.fold(
      (failure) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'send_otp_request',
          feature: 'auth',
          result: 'failed',
          context: {'email': _sanitizeEmail(email), 'error_code': failure.code},
        );
        
        LoggerService.logError(
          action: 'send_otp_request',
          feature: 'auth',
          errorMessage: 'Failed to send OTP',
          error: failure,
          context: {
            'email': _sanitizeEmail(email),
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (success) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'send_otp_request',
          feature: 'auth',
          result: 'success',
          context: {'email': _sanitizeEmail(email)},
        );
        
        LoggerService.logBusinessEvent(
          event: 'otp_sent',
          feature: 'auth',
          result: 'success',
          context: {'email': _sanitizeEmail(email)},
        );
        return Right(success);
      },
    );
  }
  
  String _sanitizeEmail(String email) {
    if (email.isEmpty) return '[empty]';
    final parts = email.split('@');
    if (parts.length != 2) return '[invalid]';
    final username = parts[0];
    final domain = parts[1];
    final maskedUsername = username.length <= 2 
        ? '*' * username.length 
        : '${username.substring(0, 2)}${'*' * (username.length - 2)}';
    return '$maskedUsername@$domain';
  }
}