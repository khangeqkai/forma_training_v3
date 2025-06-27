import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';

part 'authentication_session_entity.freezed.dart';

@freezed
class AuthenticationSessionEntity with _$AuthenticationSessionEntity {
  const factory AuthenticationSessionEntity({
    required String deviceId,
    required String sessionId,
    required DateTime startTime,
    DateTime? lastActivityTime,
    required Uint8List deviceIdBytes,
    Uint8List? deviceChallenge,
    Uint8List? appChallenge,
    Uint8List? appResponse,
    Uint8List? deviceResponse,
    @Default(false) bool isActive,
    @Default(false) bool isExpired,
    String? deviceName,
    String? deviceMacAddress,
  }) = _AuthenticationSessionEntity;
}

/// Extension methods for authentication session business logic
extension AuthenticationSessionEntityX on AuthenticationSessionEntity {
  /// Check if session has expired based on activity timeout
  bool get hasExpired {
    if (isExpired) return true;
    
    final now = DateTime.now();
    final lastActivity = lastActivityTime ?? startTime;
    const sessionTimeout = Duration(minutes: 30); // Configurable session timeout
    
    return now.difference(lastActivity) > sessionTimeout;
  }
  
  /// Get session duration
  Duration get sessionDuration {
    final endTime = lastActivityTime ?? DateTime.now();
    return endTime.difference(startTime);
  }
  
  /// Check if session is valid and active
  bool get isValid => isActive && !hasExpired;
  
  /// Get session age in minutes
  int get ageInMinutes => sessionDuration.inMinutes;
  
  /// Check if all authentication data is present
  bool get hasCompleteAuthData {
    return deviceChallenge != null &&
           appChallenge != null &&
           appResponse != null &&
           deviceResponse != null;
  }
  
  /// Get security level description
  String get securityLevel {
    if (!isActive) return 'Inactive';
    if (hasExpired) return 'Expired';
    if (hasCompleteAuthData) return 'Fully Secured';
    return 'Partial Authentication';
  }
}