import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';

part 'authentication_challenge_entity.freezed.dart';

/// Type of authentication challenge
enum ChallengeType {
  /// Challenge sent from device to app (Phase 1)
  deviceToApp,
  
  /// Challenge sent from app to device (Phase 2)
  appToDevice;
}

@freezed
class AuthenticationChallengeEntity with _$AuthenticationChallengeEntity {
  const factory AuthenticationChallengeEntity({
    required String deviceId,
    required ChallengeType type,
    required Uint8List challenge,
    required DateTime timestamp,
    Uint8List? response,
    Uint8List? deviceIdBytes,
    @Default(false) bool isValid,
    @Default(false) bool isProcessed,
    String? error,
  }) = _AuthenticationChallengeEntity;
}

/// Extension methods for authentication challenge business logic
extension AuthenticationChallengeEntityX on AuthenticationChallengeEntity {
  /// Check if challenge has expired
  bool get hasExpired {
    const challengeTimeout = Duration(seconds: 30);
    return DateTime.now().difference(timestamp) > challengeTimeout;
  }
  
  /// Check if challenge is ready for processing
  bool get isReady => !isProcessed && !hasExpired && error == null;
  
  /// Get challenge age in seconds
  int get ageInSeconds => DateTime.now().difference(timestamp).inSeconds;
  
  /// Get challenge length
  int get challengeLength => challenge.length;
  
  /// Get response length (if response exists)
  int? get responseLength => response?.length;
  
  /// Check if response is present and valid length
  bool get hasValidResponse {
    if (response == null) return false;
    
    // Expected response length: 16 bytes HMAC + 4 bytes device ID = 20 bytes
    const expectedLength = 20;
    return response!.length == expectedLength;
  }
  
  /// Get hex representation of challenge for debugging
  String get challengeHex {
    return challenge.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }
  
  /// Get hex representation of response for debugging
  String? get responseHex {
    if (response == null) return null;
    return response!.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }
  
  /// Get user-friendly description
  String get description {
    final phaseText = type == ChallengeType.deviceToApp ? 'Phase 1' : 'Phase 2';
    final directionText = type == ChallengeType.deviceToApp 
        ? 'Device → App' 
        : 'App → Device';
    
    return '$phaseText ($directionText) Authentication Challenge';
  }
  
  /// Get status description for UI
  String get statusDescription {
    if (error != null) return 'Error: $error';
    if (hasExpired) return 'Expired';
    if (isProcessed && hasValidResponse) return 'Verified';
    if (isProcessed) return 'Processed';
    if (isReady) return 'Ready';
    return 'Pending';
  }
}