import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/authentication_state_entity.dart';
import '../entities/authentication_session_entity.dart';
import '../entities/authentication_challenge_entity.dart';
import '../repositories/authentication_repository.dart';

/// Use case for validating authentication implementation and testing security
/// 
/// This use case provides validation methods to ensure the authentication
/// system is working correctly and can be used for debugging and testing
class ValidateAuthenticationUsecase {
  final AuthenticationRepository _repository;
  
  ValidateAuthenticationUsecase(this._repository);
  
  /// Test HMAC calculation with known test vectors
  /// 
  /// This validates that the HMAC implementation matches the expected
  /// results from the device documentation
  Future<Either<Failure, bool>> testHmacCalculation() async {
    return await _repository.testHmacCalculation();
  }
  
  /// Get authentication history for a device
  /// 
  /// [deviceId] - The ID of the device
  /// [limit] - Maximum number of records to return (optional)
  /// 
  /// Returns list of past authentication attempts for analysis
  Future<Either<Failure, List<AuthenticationStateEntity>>> getAuthenticationHistory(
    String deviceId, {
    int? limit,
  }) async {
    // Validate input
    if (deviceId.isEmpty) {
      return const Left(DeviceFailure(
        'Device ID cannot be empty',
        'invalid_device_id'
      ));
    }
    
    if (limit != null && limit <= 0) {
      return const Left(DeviceFailure(
        'Limit must be greater than 0',
        'invalid_limit'
      ));
    }
    
    return await _repository.getAuthenticationHistory(deviceId, limit: limit);
  }
  
  /// Store authentication challenge for debugging
  /// 
  /// [challenge] - The authentication challenge to store
  /// 
  /// This is useful for debugging authentication issues and analyzing
  /// challenge-response patterns
  Future<Either<Failure, void>> storeAuthenticationChallenge(
    AuthenticationChallengeEntity challenge
  ) async {
    // Validate challenge data
    if (challenge.deviceId.isEmpty) {
      return const Left(DeviceFailure(
        'Challenge device ID cannot be empty',
        'invalid_challenge_device_id'
      ));
    }
    
    if (challenge.challenge.isEmpty) {
      return const Left(DeviceFailure(
        'Challenge data cannot be empty',
        'invalid_challenge_data'
      ));
    }
    
    return await _repository.storeAuthenticationChallenge(challenge);
  }
  
  /// Validate authentication state consistency
  /// 
  /// [deviceId] - The ID of the device to validate
  /// 
  /// Checks if the authentication state is consistent and valid
  Future<Either<Failure, ValidationResult>> validateAuthenticationState(
    String deviceId
  ) async {
    if (deviceId.isEmpty) {
      return const Left(DeviceFailure(
        'Device ID cannot be empty',
        'invalid_device_id'
      ));
    }
    
    try {
      // Get authentication state
      final authStateResult = await _repository.getAuthenticationState(deviceId);
      
      return authStateResult.fold(
        (failure) => Left(failure),
        (authState) async {
          final issues = <String>[];
          
          // Check for timeout
          if (authState.hasTimedOut) {
            issues.add('Authentication has timed out');
          }
          
          // Check for error state
          if (authState.error != null) {
            issues.add('Authentication error: ${authState.error}');
          }
          
          // Check state consistency
          if (authState.isFullyAuthenticated) {
            if (!authState.hasAppAuthenticated || !authState.hasDeviceAuthenticated) {
              issues.add('Inconsistent authentication state: marked as fully authenticated but missing phase completion');
            }
          }
          
          // Check attempt counts
          if (authState.phase1Attempts > 5 || authState.phase2Attempts > 5) {
            issues.add('High number of authentication attempts detected');
          }
          
          // Check completion time consistency
          if (authState.completionTime != null && authState.completionTime!.isBefore(authState.startTime)) {
            issues.add('Completion time is before start time');
          }
          
          // Get session information if authenticated
          String? sessionInfo;
          if (authState.isFullyAuthenticated) {
            final sessionsResult = await _repository.getActiveSessions();
            sessionsResult.fold(
              (failure) => issues.add('Failed to get session information'),
              (sessions) {
                final deviceSession = sessions.where((s) => s.deviceId == deviceId).isNotEmpty
                    ? sessions.where((s) => s.deviceId == deviceId).first
                    : null;
                if (deviceSession == null) {
                  issues.add('No active session found for authenticated device');
                } else if (!deviceSession.isValid) {
                  issues.add('Session exists but is invalid');
                } else {
                  sessionInfo = 'Session ${deviceSession.sessionId} (${deviceSession.securityLevel})';
                }
              },
            );
          }
          
          final result = ValidationResult(
            isValid: issues.isEmpty,
            issues: issues,
            authState: authState,
            sessionInfo: sessionInfo,
          );
          
          return Right(result);
        },
      );
      
    } catch (e) {
      return Left(DeviceFailure(
        'Validation failed: ${e.toString()}',
        'validation_error'
      ));
    }
  }
  
  /// Get authentication statistics for monitoring
  /// 
  /// [deviceId] - The ID of the device (optional, for all devices if null)
  /// 
  /// Returns statistics about authentication attempts and success rates
  Future<Either<Failure, AuthenticationStats>> getAuthenticationStats({
    String? deviceId,
  }) async {
    try {
      final Map<String, List<AuthenticationStateEntity>> allHistory = {};
      
      if (deviceId != null) {
        // Get history for specific device
        final historyResult = await _repository.getAuthenticationHistory(deviceId);
        return historyResult.fold(
          (failure) => Left(failure),
          (history) {
            allHistory[deviceId] = history;
            return Right(_calculateStats(allHistory));
          },
        );
      } else {
        // This would require getting all device IDs, which isn't available in current implementation
        // For now, return empty stats
        return Right(_calculateStats(allHistory));
      }
      
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to get authentication statistics: ${e.toString()}',
        'stats_error'
      ));
    }
  }
  
  AuthenticationStats _calculateStats(Map<String, List<AuthenticationStateEntity>> allHistory) {
    int totalAttempts = 0;
    int successfulAttempts = 0;
    int failedAttempts = 0;
    int timeouts = 0;
    final List<Duration> authDurations = [];
    
    for (final history in allHistory.values) {
      for (final state in history) {
        totalAttempts++;
        
        if (state.isFullyAuthenticated) {
          successfulAttempts++;
          
          if (state.completionTime != null) {
            authDurations.add(state.completionTime!.difference(state.startTime));
          }
        } else {
          failedAttempts++;
          
          if (state.hasTimedOut) {
            timeouts++;
          }
        }
      }
    }
    
    final averageAuthTime = authDurations.isNotEmpty
        ? authDurations.reduce((a, b) => Duration(milliseconds: a.inMilliseconds + b.inMilliseconds)) ~/ authDurations.length
        : Duration.zero;
    
    final successRate = totalAttempts > 0 ? (successfulAttempts / totalAttempts * 100) : 0.0;
    
    return AuthenticationStats(
      totalAttempts: totalAttempts,
      successfulAttempts: successfulAttempts,
      failedAttempts: failedAttempts,
      timeouts: timeouts,
      successRate: successRate,
      averageAuthTime: averageAuthTime,
    );
  }
}

/// Result of authentication state validation
class ValidationResult {
  final bool isValid;
  final List<String> issues;
  final AuthenticationStateEntity authState;
  final String? sessionInfo;
  
  const ValidationResult({
    required this.isValid,
    required this.issues,
    required this.authState,
    this.sessionInfo,
  });
}

/// Authentication statistics for monitoring
class AuthenticationStats {
  final int totalAttempts;
  final int successfulAttempts;
  final int failedAttempts;
  final int timeouts;
  final double successRate;
  final Duration averageAuthTime;
  
  const AuthenticationStats({
    required this.totalAttempts,
    required this.successfulAttempts,
    required this.failedAttempts,
    required this.timeouts,
    required this.successRate,
    required this.averageAuthTime,
  });
}

