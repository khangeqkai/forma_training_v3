import 'package:freezed_annotation/freezed_annotation.dart';

part 'ota_status_entity.freezed.dart';

@freezed
class OtaStatusEntity with _$OtaStatusEntity {
  const factory OtaStatusEntity({
    required OtaStatusCode statusCode,
    required int progressPercentage,
    @Default(0) int expectedCrc32,
    @Default(0) int computedCrc32,
    required DateTime timestamp,
  }) = _OtaStatusEntity;

  const OtaStatusEntity._();

  /// Check if OTA is active
  bool get isActive {
    return statusCode == const OtaStatusCode.active();
  }

  /// Check if OTA completed successfully
  bool get isSuccess {
    return statusCode == const OtaStatusCode.success();
  }

  /// Check if OTA failed
  bool get isError {
    return statusCode.isError;
  }

  /// Check if OTA is idle (ready for new session)
  bool get isIdle {
    return statusCode == const OtaStatusCode.idle();
  }

  /// Get CRC32 values as hex strings for display
  String get expectedCrc32Hex {
    return expectedCrc32.toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  String get computedCrc32Hex {
    return computedCrc32.toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  /// Check if CRC32 values match
  bool get crc32Match {
    return expectedCrc32 != 0 && expectedCrc32 == computedCrc32;
  }

  /// Get status message for display
  String get statusMessage {
    if (isActive) {
      return 'Transfer in progress: $progressPercentage%';
    }
    return statusCode.displayName;
  }

  /// Parse status from BLE characteristic bytes (10 bytes)
  static OtaStatusEntity fromBytes(List<int> bytes) {
    if (bytes.length < 10) {
      throw ArgumentError('Status bytes must be at least 10 bytes long');
    }

    // Byte 0: Status Code
    final statusCode = OtaStatusCode.fromByte(bytes[0]);
    
    // Byte 1: Progress Percentage
    final progress = bytes[1];
    
    // Bytes 2-5: Expected CRC32 (little-endian)
    final expectedCrc32 = (bytes[5] << 24) | 
                         (bytes[4] << 16) | 
                         (bytes[3] << 8) | 
                         bytes[2];
    
    // Bytes 6-9: Computed CRC32 (little-endian)
    final computedCrc32 = (bytes[9] << 24) | 
                         (bytes[8] << 16) | 
                         (bytes[7] << 8) | 
                         bytes[6];

    return OtaStatusEntity(
      statusCode: statusCode,
      progressPercentage: progress,
      expectedCrc32: expectedCrc32,
      computedCrc32: computedCrc32,
      timestamp: DateTime.now(),
    );
  }
}

@freezed
class OtaStatusCode with _$OtaStatusCode {
  // Status codes from the BLE OTA protocol documentation
  const factory OtaStatusCode.idle() = _Idle;                    // 0x00
  const factory OtaStatusCode.active() = _Active;                // 0x01
  const factory OtaStatusCode.success() = _Success;              // 0x02
  const factory OtaStatusCode.errorBattery() = _ErrorBattery;    // 0x10
  const factory OtaStatusCode.errorSize() = _ErrorSize;          // 0x11
  const factory OtaStatusCode.errorCrc32() = _ErrorCrc32;        // 0x12
  const factory OtaStatusCode.errorWrite() = _ErrorWrite;        // 0x13
  const factory OtaStatusCode.errorFinalize() = _ErrorFinalize;  // 0x14
  const factory OtaStatusCode.errorAlreadyActive() = _ErrorAlreadyActive; // 0x15
  const factory OtaStatusCode.unknown({required int code}) = _Unknown;

  const OtaStatusCode._();

  int get byteValue {
    return when(
      idle: () => 0x00,
      active: () => 0x01,
      success: () => 0x02,
      errorBattery: () => 0x10,
      errorSize: () => 0x11,
      errorCrc32: () => 0x12,
      errorWrite: () => 0x13,
      errorFinalize: () => 0x14,
      errorAlreadyActive: () => 0x15,
      unknown: (code) => code,
    );
  }

  String get displayName {
    return when(
      idle: () => 'Ready',
      active: () => 'Active',
      success: () => 'Success',
      errorBattery: () => 'Battery too low',
      errorSize: () => 'Invalid firmware size',
      errorCrc32: () => 'CRC32 verification failed',
      errorWrite: () => 'Data write failed',
      errorFinalize: () => 'Finalization failed',
      errorAlreadyActive: () => 'OTA already in progress',
      unknown: (code) => 'Unknown error (0x${code.toRadixString(16)})',
    );
  }

  bool get isError {
    return when(
      idle: () => false,
      active: () => false,
      success: () => false,
      errorBattery: () => true,
      errorSize: () => true,
      errorCrc32: () => true,
      errorWrite: () => true,
      errorFinalize: () => true,
      errorAlreadyActive: () => true,
      unknown: (code) => true,
    );
  }

  String get errorDescription {
    return when(
      idle: () => '',
      active: () => '',
      success: () => '',
      errorBattery: () => 'Device battery level is below 30%. Please charge the device before updating.',
      errorSize: () => 'Firmware size is invalid. Must be between 100KB and 2MB.',
      errorCrc32: () => 'Firmware integrity check failed. The firmware file may be corrupted.',
      errorWrite: () => 'Failed to write firmware data to device. Check BLE connection.',
      errorFinalize: () => 'Failed to finalize firmware update. Device may need manual recovery.',
      errorAlreadyActive: () => 'Another OTA update is already in progress.',
      unknown: (code) => 'An unknown error occurred during the update process.',
    );
  }

  static OtaStatusCode fromByte(int byte) {
    switch (byte) {
      case 0x00:
        return const OtaStatusCode.idle();
      case 0x01:
        return const OtaStatusCode.active();
      case 0x02:
        return const OtaStatusCode.success();
      case 0x10:
        return const OtaStatusCode.errorBattery();
      case 0x11:
        return const OtaStatusCode.errorSize();
      case 0x12:
        return const OtaStatusCode.errorCrc32();
      case 0x13:
        return const OtaStatusCode.errorWrite();
      case 0x14:
        return const OtaStatusCode.errorFinalize();
      case 0x15:
        return const OtaStatusCode.errorAlreadyActive();
      default:
        return OtaStatusCode.unknown(code: byte);
    }
  }
}