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
}