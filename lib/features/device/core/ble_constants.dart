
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

  // Standard BLE characteristic UUIDs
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
  
  /// Calibration characteristic UUIDs
  static const String calibrationCommandUuid = "12345678-1234-1234-1234-123456789AC7";
  static const String calibrationStatusUuid = "12345678-1234-1234-1234-123456789AC8";
  static const String calibrationDataUuid = "12345678-1234-1234-1234-123456789AC9";
  
  /// Gesture detection characteristic UUID
  static const String gestureConfigUuid = "12345678-1234-1234-1234-123456789ACA";
  
  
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
  static const int trainingDataLength = 6; // IEEE 754 float (4 bytes) + gesture state (1 byte) + hall sensor state (1 byte)
  static const double trainingDataMinValue = 0.0;
  static const double trainingDataMaxValue = 150.0;
  static const int trainingDataFrequency = 67; // Hz (updated from API spec)
  
  /// Training session limits
  static const int maxTrainingDataPoints = 300; // 5 seconds at 60Hz - sufficient for chart display
  static const Duration trainingSessionTimeout = Duration(minutes: 30);
  
  /// UI update configuration for training mode
  static const Duration trainingUiUpdateInterval = Duration(milliseconds: 200); // Reduced to 5Hz UI updates to prevent chart jitter
  
  // Gesture Detection Configuration
  /// Gesture state values
  static const int gestureNone = 0;
  static const int gestureFlipDetected = 1;
  
  /// Gesture detection parameters
  static const Duration gesturePersistenceTimeout = Duration(milliseconds: 500);
  static const Duration gestureDebounceTime = Duration(milliseconds: 250);
  static const int gestureMinDuration = 25; // milliseconds
  static const double gestureThresholdHigh = 1800000.0; // degrees/sec
  static const double gestureThresholdLow = 1500000.0; // degrees/sec
  
  
  // Calibration Configuration
  /// Calibration command values
  static const int calibrationStartTare = 0x01;
  static const int calibrationStartCalibration = 0x02;
  
  /// Calibration timing constants
  static const Duration calibrationSamplingDuration = Duration(seconds: 10);
  static const Duration calibrationTimeout = Duration(seconds: 15);
  static const Duration calibrationProgressInterval = Duration(seconds: 1);
  
  /// Calibration data format
  static const int calibrationDataLength = 16; // 16-byte packet from device
  static const int calibrationFloatLength = 4; // IEEE 754 float (4 bytes)
  static const int calibrationInt32Length = 4; // 32-bit integer (4 bytes)
  
  /// Calibration weight validation
  static const double calibrationMinWeight = 0.1; // kg
  static const double calibrationMaxWeight = 100.0; // kg
  static const double calibrationRecommendedMin = 1.0; // kg
  static const double calibrationRecommendedMax = 50.0; // kg
}