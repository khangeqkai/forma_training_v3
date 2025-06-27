import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/authentication_state_entity.dart';
import '../entities/authentication_session_entity.dart';
import '../entities/authentication_challenge_entity.dart';

/// Repository interface for device authentication operations
/// 
/// This repository handles the secure authentication process between the app
/// and Forma devices using HMAC-SHA256 bidirectional authentication
abstract class AuthenticationRepository {
  /// Perform full bidirectional authentication with a device
  /// 
  /// Returns [AuthenticationSessionEntity] on successful authentication
  /// or [Failure] if authentication fails
  Future<Either<Failure, AuthenticationSessionEntity>> authenticateDevice(
    BluetoothDevice device
  );
  
  /// Check if a device is currently authenticated
  /// 
  /// Returns authentication state for the specified device
  Future<Either<Failure, AuthenticationStateEntity>> getAuthenticationState(
    String deviceId
  );
  
  /// Verify if an existing session is still valid
  /// 
  /// Checks session expiration and device connectivity
  Future<Either<Failure, bool>> isSessionValid(String sessionId);
  
  /// Invalidate an authentication session
  /// 
  /// Clears session data and forces re-authentication on next connection
  Future<Either<Failure, void>> invalidateSession(String sessionId);
  
  /// Get active authentication sessions
  /// 
  /// Returns list of currently active authentication sessions
  Future<Either<Failure, List<AuthenticationSessionEntity>>> getActiveSessions();
  
  /// Get authentication history for a device
  /// 
  /// Returns list of past authentication attempts for debugging/monitoring
  Future<Either<Failure, List<AuthenticationStateEntity>>> getAuthenticationHistory(
    String deviceId, {
    int? limit,
  });
  
  /// Store authentication challenge for debugging/monitoring
  /// 
  /// Saves challenge-response data for analysis and troubleshooting
  Future<Either<Failure, void>> storeAuthenticationChallenge(
    AuthenticationChallengeEntity challenge
  );
  
  /// Clean up expired sessions and authentication data
  /// 
  /// Removes old sessions and authentication records to prevent data bloat
  Future<Either<Failure, void>> cleanupExpiredData();
  
  /// Test HMAC calculation with known test vectors
  /// 
  /// Validates the HMAC implementation using test data from device documentation
  Future<Either<Failure, bool>> testHmacCalculation();
}