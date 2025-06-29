import 'dart:typed_data';

/// Configuration constants for BLE operations
/// 
/// These values have been tested and optimized for Forma device connectivity
class BleConstants {
  BleConstants._();

  // Scanning Configuration
  /// Device scan timeout duration
  /// Tested value: 5 seconds provides optimal discovery time for Forma devices
  static const Duration scanTimeout = Duration(seconds: 5);

  // Connection Configuration
  /// Maximum time to wait for device connection
  static const Duration connectionTimeout = Duration(seconds: 15);

  // Retry Configuration  
  /// Initial retry delay for failed connections
  static const Duration initialRetryDelay = Duration(seconds: 3);
  
  /// Maximum retry delay (for exponential backoff)
  static const Duration maxRetryDelay = Duration(seconds: 30);
  
  /// Maximum number of connection retry attempts
  static const int maxRetryAttempts = 3;
  
  /// Exponential backoff multiplier
  static const double retryBackoffMultiplier = 2.0;

  // Device Configuration
  /// Forma device name prefix for filtering
  static const String formaDevicePrefix = 'Forma#';
  
  /// Maximum distance for device discovery (informational)
  static const String maxRecommendedDistance = '10 meters';
  
  /// Optimal distance for device discovery (informational)  
  static const String optimalDistance = '3 meters';

  // Signal Strength Thresholds (RSSI values)
  /// Excellent signal strength threshold
  static const int excellentSignalThreshold = -50;
  
  /// Good signal strength threshold
  static const int goodSignalThreshold = -70;
  
  /// Fair signal strength threshold
  static const int fairSignalThreshold = -85;

  // BLE Security Configuration
  /// Custom service UUID for Forma device authentication
  static const String customServiceUuid = "12345678-1234-1234-1234-123456789ABC";
  
  /// Authentication characteristic UUIDs
  static const String deviceChallengeUuid = "12345678-1234-1234-1234-123456789AC0";
  static const String appResponseUuid = "12345678-1234-1234-1234-123456789AC1";
  static const String appChallengeUuid = "12345678-1234-1234-1234-123456789AC2";
  static const String deviceResponseUuid = "12345678-1234-1234-1234-123456789AC3";
  static const String authStatusUuid = "12345678-1234-1234-1234-123456789AC4";
  
  /// Standard BLE characteristic UUIDs (available after authentication)
  static const String batteryLevelUuid = "2A19";
  static const String deviceNameUuid = "2A00";
  
  /// Device Information Service characteristics (0x180A)
  static const String firmwareRevisionUuid = "2A26";
  static const String manufacturerNameUuid = "2A29";
  static const String modelNumberUuid = "2A24";
  static const String hardwareRevisionUuid = "2A27";
  static const String serialNumberUuid = "2A25";
  static const String softwareRevisionUuid = "2A28";
  static const String systemIdUuid = "2A23";
  static const String pnpIdUuid = "2A50";
  
  /// Custom device management characteristic UUIDs
  static const String nameChangeUuid = "12345678-1234-1234-1234-123456789ABD";
  static const String sleepTimeUuid = "12345678-1234-1234-1234-123456789ABE";
  
  /// Training mode characteristic UUIDs
  static const String trainingModeControlUuid = "12345678-1234-1234-1234-123456789AC5";
  static const String trainingDataStreamUuid = "12345678-1234-1234-1234-123456789AC6";
  
  // Authentication Configuration
  /// Authentication timeout (30 seconds for testing, 2 seconds for production)
  static const Duration authTimeout = Duration(seconds: 30);
  
  /// Production authentication timeout
  static const Duration authTimeoutProduction = Duration(seconds: 2);
  
  /// Challenge length in bytes
  static const int challengeLength = 16;
  
  /// HMAC result length in bytes (truncated from SHA256)
  static const int hmacLength = 16;
  
  /// Device ID length in bytes
  static const int deviceIdLength = 4;
  
  /// Authentication response length (HMAC + Device ID)
  static const int authResponseLength = hmacLength + deviceIdLength;
  
  /// Test shared secret for development (32 bytes)
  /// WARNING: Never use this in production
  static final Uint8List testSharedSecret = Uint8List.fromList([
    0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
    0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F,
    0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
    0x18, 0x19, 0x1A, 0x1B, 0x1C, 0x1D, 0x1E, 0x1F
  ]);
  
  
  // Authentication States
  /// No authentication completed
  static const int authStateNone = 0;
  
  /// App authenticated to device (Phase 1 complete)
  static const int authStateAppAuthenticated = 1;
  
  /// Full bidirectional authentication (Phase 2 complete)
  static const int authStateFullyAuthenticated = 2;
  
  // Timeout Utilities
  /// Calculate retry delay with exponential backoff
  static Duration getRetryDelay(int attemptNumber) {
    if (attemptNumber <= 0) return initialRetryDelay;
    
    final delay = initialRetryDelay * 
        (retryBackoffMultiplier * attemptNumber);
    
    // Cap at maximum delay
    return delay > maxRetryDelay ? maxRetryDelay : delay;
  }
  
  /// Check if should retry based on attempt count
  static bool shouldRetry(int attemptNumber) {
    return attemptNumber < maxRetryAttempts;
  }
  
  // Training Mode Configuration
  /// Training mode commands
  static const int trainingModeStart = 0x01;
  static const int trainingModeStop = 0x00;
  
  /// Training data configuration
  static const int trainingDataLength = 4; // IEEE 754 float (4 bytes)
  static const double trainingDataMinValue = 0.0;
  static const double trainingDataMaxValue = 150.0;
  static const int trainingDataFrequency = 60; // Hz
  
  /// Training session limits
  static const int maxTrainingDataPoints = 3600; // 1 minute at 60Hz
  static const Duration trainingSessionTimeout = Duration(minutes: 30);
  
  /// UI update configuration for training mode
  static const Duration trainingUiUpdateInterval = Duration(milliseconds: 100); // 10Hz UI updates
}