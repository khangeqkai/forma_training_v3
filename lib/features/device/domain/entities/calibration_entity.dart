import 'package:freezed_annotation/freezed_annotation.dart';

part 'calibration_entity.freezed.dart';

/// Calibration status codes from the device (SystemState Values - API v3)
enum CalibrationStatus {
  idle(0x01),           // Ready for calibration commands
  tareProcessing(0x03), // Collecting tare samples (3200 samples)
  calibrationProcessing(0x04), // Collecting calibration samples (3200 samples)
  calibrationComplete(0x05), // Full calibration completed - device ready
  error(0xFF);          // Calibration process failed

  const CalibrationStatus(this.code);
  final int code;

  /// Create status from device status code
  static CalibrationStatus fromCode(int code) {
    for (final status in CalibrationStatus.values) {
      if (status.code == code) return status;
    }
    return CalibrationStatus.error;
  }

  /// Check if calibration is currently processing
  bool get isProcessing => this == tareProcessing || this == calibrationProcessing;

  /// Check if calibration is completed successfully
  bool get isCompleted => this == calibrationComplete;

  /// Check if calibration has an error
  bool get hasError => this == error;

  /// Get user-friendly status message
  String get message {
    switch (this) {
      case idle:
        return 'Ready for calibration';
      case tareProcessing:
        return 'Collecting zero offset samples...';
      case calibrationProcessing:
        return 'Collecting calibration samples...';
      case calibrationComplete:
        return 'Calibration completed successfully';
      case error:
        return 'Calibration failed - please try again';
    }
  }
}

/// Current calibration phase
enum CalibrationPhase {
  none,        // No calibration in progress
  tare,        // Phase 1: Tare process (empty scale)
  calibration, // Phase 2: Calibration process (known weight)
  completed;   // Calibration finished

  /// Get user instruction for current phase
  String getInstruction(double knownWeight) {
    switch (this) {
      case none:
        return 'Ready to begin calibration';
      case tare:
        return 'Remove all weight from the scale and press Start Tare';
      case calibration:
        return 'Place ${knownWeight.toStringAsFixed(1)} kg weight on the scale and press Start Calibration';
      case completed:
        return 'Calibration complete! You may now remove the weight.';
    }
  }
}

/// Calibration data from the device (16-byte packet)
@freezed
class CalibrationData with _$CalibrationData {
  const factory CalibrationData({
    @Default(0) int zeroOffset,           // Bytes 0-3: Zero offset (tare reading)
    @Default(0.0) double calibratedWeight, // Bytes 4-7: Calibrated weight in kg
    @Default(0) int rawReading,           // Bytes 8-11: Raw reading with known weight
    @Default(0.0) double calibrationFactor, // Bytes 12-15: Calculated calibration factor
  }) = _CalibrationData;

  const CalibrationData._();

  /// Check if calibration data is valid
  bool get isValid => 
    calibrationFactor > 0 && 
    calibratedWeight > 0 && 
    calibratedWeight <= 100.0; // Reasonable weight range

  /// Get formatted calibration summary
  String get summary =>
    'Weight: ${calibratedWeight.toStringAsFixed(2)} kg, '
    'Factor: ${calibrationFactor.toStringAsFixed(2)}, '
    'Zero: $zeroOffset';
}

/// Complete calibration entity with all state and progress tracking
@freezed
class CalibrationEntity with _$CalibrationEntity {
  const factory CalibrationEntity({
    @Default(CalibrationStatus.idle) CalibrationStatus status,
    @Default(CalibrationPhase.none) CalibrationPhase phase,
    @Default(0.0) double progress,        // Progress from 0.0 to 1.0 for current phase
    @Default(0) int remainingSeconds,     // Countdown for sampling phases
    @Default(false) bool isConnected,     // BLE device connection status
    @Default(0.0) double knownWeight,     // Weight value for calibration phase
    CalibrationData? calibrationData,     // Final calibration results
    String? errorMessage,                 // Error details for user display
    DateTime? lastUpdated,                // Last status update timestamp
  }) = _CalibrationEntity;

  const CalibrationEntity._();

  /// Check if device is ready for calibration
  bool get isReady => isConnected && status == CalibrationStatus.idle;

  /// Check if currently processing (show progress indicators)
  bool get isProcessing => status.isProcessing;

  /// Check if calibration is completed successfully
  bool get isCompleted => status.isCompleted && calibrationData != null;

  /// Check if there's an error state
  bool get hasError => status.hasError || errorMessage != null;

  /// Get current phase instruction for user
  String get currentInstruction => phase.getInstruction(knownWeight);

  /// Get progress percentage as string for display
  String get progressText => '${(progress * 100).toInt()}%';

  /// Check if tare phase can be started
  bool get canStartTare => 
    isConnected && 
    status == CalibrationStatus.idle && 
    phase == CalibrationPhase.none;

  /// Check if calibration phase can be started
  bool get canStartCalibration => 
    isConnected && 
    status == CalibrationStatus.idle && 
    phase == CalibrationPhase.tare &&
    knownWeight > 0;

  /// Check if user should place known weight
  bool get shouldPlaceWeight => 
    status == CalibrationStatus.idle && 
    phase == CalibrationPhase.tare;

  /// Get next action button text
  String get nextActionText {
    if (!isConnected) return 'Connect Device';
    if (canStartTare) return 'Start Tare';
    if (canStartCalibration) return 'Start Calibration';
    if (shouldPlaceWeight) return 'Ready for Calibration';
    if (isProcessing) return 'Processing...';
    if (isCompleted) return 'Start New Calibration';
    if (hasError) return 'Retry';
    return 'Not Ready';
  }
}