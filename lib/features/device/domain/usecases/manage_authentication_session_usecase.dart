import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/authentication_session_entity.dart';
import '../repositories/authentication_repository.dart';

/// Use case for managing authentication sessions
/// 
/// This use case handles session validation, invalidation, and cleanup operations
/// to ensure secure session management throughout the app lifecycle
class ManageAuthenticationSessionUsecase {
  final AuthenticationRepository _repository;
  
  ManageAuthenticationSessionUsecase(this._repository);
  
  /// Check if a session is still valid
  /// 
  /// [sessionId] - The ID of the session to validate
  /// 
  /// Returns true if the session exists and is still valid
  Future<Either<Failure, bool>> isSessionValid(String sessionId) async {
    // Validate input
    if (sessionId.isEmpty) {
      return const Left(DeviceFailure(
        'Session ID cannot be empty',
        'invalid_session_id'
      ));
    }
    
    return await _repository.isSessionValid(sessionId);
  }
  
  /// Invalidate a specific session
  /// 
  /// [sessionId] - The ID of the session to invalidate
  /// 
  /// This forces the session to expire and requires re-authentication
  Future<Either<Failure, void>> invalidateSession(String sessionId) async {
    // Validate input
    if (sessionId.isEmpty) {
      return const Left(DeviceFailure(
        'Session ID cannot be empty',
        'invalid_session_id'
      ));
    }
    
    return await _repository.invalidateSession(sessionId);
  }
  
  /// Get all currently active sessions
  /// 
  /// Returns list of active authentication sessions
  Future<Either<Failure, List<AuthenticationSessionEntity>>> getActiveSessions() async {
    return await _repository.getActiveSessions();
  }
  
  /// Invalidate all active sessions
  /// 
  /// This is useful for security purposes (e.g., user logout, security breach)
  Future<Either<Failure, void>> invalidateAllSessions() async {
    final sessionsResult = await _repository.getActiveSessions();
    
    return sessionsResult.fold(
      (failure) => Left(failure),
      (sessions) async {
        // Invalidate each session
        for (final session in sessions) {
          final invalidateResult = await _repository.invalidateSession(session.sessionId);
          
          // If any invalidation fails, return the failure
          if (invalidateResult.isLeft) {
            return invalidateResult;
          }
        }
        
        return const Right(null);
      },
    );
  }
  
  /// Clean up expired sessions and authentication data
  /// 
  /// This should be called periodically to prevent data bloat
  Future<Either<Failure, void>> cleanupExpiredData() async {
    return await _repository.cleanupExpiredData();
  }
  
  /// Get active session for a specific device
  /// 
  /// [deviceId] - The ID of the device
  /// 
  /// Returns the active session for the device, if any
  Future<Either<Failure, AuthenticationSessionEntity?>> getActiveSessionForDevice(
    String deviceId
  ) async {
    if (deviceId.isEmpty) {
      return const Left(DeviceFailure(
        'Device ID cannot be empty',
        'invalid_device_id'
      ));
    }
    
    final sessionsResult = await _repository.getActiveSessions();
    
    return sessionsResult.fold(
      (failure) => Left(failure),
      (sessions) {
        final filteredSessions = sessions
            .where((session) => session.deviceId == deviceId && session.isValid);
        final deviceSession = filteredSessions.isNotEmpty 
            ? filteredSessions.first 
            : null;
        
        return Right(deviceSession);
      },
    );
  }
  
  /// Check if a device has an active authentication session
  /// 
  /// [deviceId] - The ID of the device to check
  /// 
  /// Returns true if the device has a valid active session
  Future<Either<Failure, bool>> hasActiveSession(String deviceId) async {
    final sessionResult = await getActiveSessionForDevice(deviceId);
    
    return sessionResult.fold(
      (failure) => Left(failure),
      (session) => Right(session != null),
    );
  }
  
  /// Get session security level description
  /// 
  /// [sessionId] - The ID of the session
  /// 
  /// Returns a user-friendly description of the session's security level
  Future<Either<Failure, String>> getSessionSecurityLevel(String sessionId) async {
    final sessionsResult = await _repository.getActiveSessions();
    
    return sessionsResult.fold(
      (failure) => Left(failure),
      (sessions) {
        final filteredSessions = sessions
            .where((s) => s.sessionId == sessionId);
        final session = filteredSessions.isNotEmpty
            ? filteredSessions.first
            : null;
        
        if (session == null) {
          return const Left(DeviceFailure(
            'Session not found',
            'session_not_found'
          ));
        }
        
        return Right(session.securityLevel);
      },
    );
  }
}

