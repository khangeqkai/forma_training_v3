import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  const VerifyOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, UserEntity>> call(String email, String otp) async {
    final stopwatch = LoggerService.startPerformanceTracking('verify_otp', feature: 'auth');
    
    LoggerService.logSystemAction(
      action: 'verify_otp',
      feature: 'auth',
      context: {
        'email': _sanitizeEmail(email),
        'otp_length': otp.length,
        'otp_pattern': _getOtpPattern(otp),
      },
      result: 'initiated',
    );

    final result = await _repository.verifyOtp(email, otp);
    
    return result.fold(
      (failure) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'verify_otp',
          feature: 'auth',
          result: 'failed',
          context: {
            'email': _sanitizeEmail(email),
            'error_code': failure.code,
            'verification_failed': true,
          },
        );
        
        LoggerService.logError(
          action: 'verify_otp',
          feature: 'auth',
          errorMessage: 'OTP verification failed',
          error: failure,
          context: {
            'email': _sanitizeEmail(email),
            'error_code': failure.code,
            'error_message': failure.message,
            'otp_length': otp.length,
          },
        );
        
        LoggerService.logBusinessEvent(
          event: 'otp_verification_failed',
          feature: 'auth',
          result: 'failed',
          context: {
            'email': _sanitizeEmail(email),
            'error_code': failure.code,
            'failure_reason': failure.message,
          },
        );
        
        return Left(failure);
      },
      (user) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'verify_otp',
          feature: 'auth',
          result: 'success',
          context: {
            'email': _sanitizeEmail(email),
            'user_id': user.id,
          },
        );
        
        LoggerService.logBusinessEvent(
          event: 'user_authentication_completed',
          feature: 'auth',
          result: 'success',
          context: {
            'user_id': user.id,
            'user_email': _sanitizeEmail(user.email),
            'authentication_method': 'otp',
            'email_confirmed_at': user.emailConfirmedAt?.toIso8601String(),
          },
        );
        
        return Right(user);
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
  
  String _getOtpPattern(String otp) {
    return otp.split('').map((char) => RegExp(r'\d').hasMatch(char) ? 'N' : 'X').join('');
  }
}