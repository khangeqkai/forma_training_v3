import '../../domain/entities/auth_state.dart';
import '../../../../core/services/logger_service.dart';

class AuthRateLimiter {
  static bool isRateLimited(AuthState state) {
    final rateLimitUntil = state.rateLimitUntil;
    if (rateLimitUntil == null) return false;
    
    return DateTime.now().isBefore(rateLimitUntil);
  }
  
  static String getRateLimitWaitTime(AuthState state) {
    final rateLimitUntil = state.rateLimitUntil;
    if (rateLimitUntil == null) return 'a few minutes';
    
    final remaining = rateLimitUntil.difference(DateTime.now());
    if (remaining.inMinutes > 0) {
      final minutes = remaining.inMinutes;
      return '$minutes minute${minutes > 1 ? 's' : ''}';
    } else if (remaining.inSeconds > 0) {
      final seconds = remaining.inSeconds;
      return '$seconds second${seconds > 1 ? 's' : ''}';
    }
    
    return 'a few seconds';
  }
  
  static DateTime setRateLimit(AuthState state, String? errorMessage) {
    // Try to extract rate limit duration from error message
    DateTime rateLimitUntil;
    
    if (errorMessage?.toLowerCase().contains('minute') == true) {
      final minutes = _extractNumberFromMessage(errorMessage!, 'minute');
      rateLimitUntil = DateTime.now().add(Duration(minutes: minutes ?? 5));
    } else if (errorMessage?.toLowerCase().contains('second') == true) {
      final seconds = _extractNumberFromMessage(errorMessage!, 'second');
      rateLimitUntil = DateTime.now().add(Duration(seconds: seconds ?? 60));
    } else {
      // Default rate limit based on attempt count
      final emailAttempts = state.failedEmailAttempts;
      if (emailAttempts >= 5) {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 15));
      } else if (emailAttempts >= 3) {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 5));
      } else {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 2));
      }
    }
    
    return rateLimitUntil;
  }
  
  static int? _extractNumberFromMessage(String message, String unit) {
    final pattern = RegExp('(\\d+)\\s*${unit}s?', caseSensitive: false);
    final match = pattern.firstMatch(message);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  static void logRateLimitEnforced({
    required String email,
    required AuthState state,
    required String waitTime,
  }) {
    LoggerService.logBusinessEvent(
      event: 'rate_limit_enforced',
      feature: 'auth',
      result: 'blocked',
      context: {
        'email': email,
        'wait_time': waitTime,
        'failed_attempts': state.failedEmailAttempts,
        'rate_limit_until': state.rateLimitUntil?.toIso8601String(),
      },
    );
  }

  static void logRateLimitTriggered({
    required String email,
    required String errorCode,
    required String waitTime,
  }) {
    LoggerService.logBusinessEvent(
      event: 'rate_limit_triggered',
      feature: 'auth',
      result: 'rate_limited',
      context: {
        'email': email,
        'error_code': errorCode,
        'rate_limit_duration': waitTime,
      },
    );
  }
}