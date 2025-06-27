import 'package:freezed_annotation/freezed_annotation.dart';

part 'authentication_state_entity.freezed.dart';

/// Authentication states for BLE device security
enum AuthState {
  /// No authentication attempted or completed
  none(0),
  
  /// Phase 1 complete - app authenticated to device
  appAuthenticated(1),
  
  /// Phase 2 complete - full bidirectional authentication
  fullyAuthenticated(2);
  
  const AuthState(this.value);
  
  /// Raw integer value for BLE characteristic
  final int value;
  
  /// Create AuthState from raw value
  static AuthState fromValue(int value) {
    switch (value) {
      case 0:
        return AuthState.none;
      case 1:
        return AuthState.appAuthenticated;
      case 2:
        return AuthState.fullyAuthenticated;
      default:
        return AuthState.none;
    }
  }
}

@freezed
class AuthenticationStateEntity with _$AuthenticationStateEntity {
  const factory AuthenticationStateEntity({
    required String deviceId,
    required AuthState authState,
    required DateTime startTime,
    DateTime? completionTime,
    String? error,
    @Default(false) bool isInProgress,
    @Default(false) bool hasAppAuthenticated,
    @Default(false) bool hasDeviceAuthenticated,
    @Default(0) int phase1Attempts,
    @Default(0) int phase2Attempts,
    DateTime? lastAttemptTime,
  }) = _AuthenticationStateEntity;
}

/// Extension methods for authentication state business logic
extension AuthenticationStateEntityX on AuthenticationStateEntity {
  /// Check if authentication is complete (both phases)
  bool get isFullyAuthenticated => authState == AuthState.fullyAuthenticated;
  
  /// Check if app authentication (phase 1) is complete
  bool get isAppAuthenticated => 
      authState == AuthState.appAuthenticated || 
      authState == AuthState.fullyAuthenticated;
  
  /// Check if authentication has timed out
  bool get hasTimedOut {
    final now = DateTime.now();
    const timeoutDuration = Duration(seconds: 30); // Can be configurable
    return now.difference(startTime) > timeoutDuration;
  }
  
  /// Get authentication progress percentage (0-100)
  int get progressPercentage {
    switch (authState) {
      case AuthState.none:
        return isInProgress ? 10 : 0;
      case AuthState.appAuthenticated:
        return 50;
      case AuthState.fullyAuthenticated:
        return 100;
    }
  }
  
  /// Get user-friendly status description
  String get statusDescription {
    if (error != null) {
      return 'Authentication failed: $error';
    }
    
    switch (authState) {
      case AuthState.none:
        return isInProgress ? 'Starting authentication...' : 'Not authenticated';
      case AuthState.appAuthenticated:
        return 'Verifying device authenticity...';
      case AuthState.fullyAuthenticated:
        return 'Fully authenticated and secure';
    }
  }
  
  /// Check if retry is allowed based on attempt counts
  bool get canRetry {
    const maxAttempts = 3;
    return phase1Attempts < maxAttempts && phase2Attempts < maxAttempts;
  }
}