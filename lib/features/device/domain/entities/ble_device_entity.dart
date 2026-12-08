import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/ble_constants.dart';

part 'ble_device_entity.freezed.dart';

@freezed
class BleDeviceEntity with _$BleDeviceEntity {
  const factory BleDeviceEntity({
    required String id,
    required String name,
    required String platformName,
    required int rssi,
    required bool isConnectable,
    required bool isConnected,
    @Default([]) List<String> serviceUuids,
    DateTime? lastSeen,
    Map<String, dynamic>? manufacturerData,
    int? batteryLevel, // Battery percentage (0-100)
  }) = _BleDeviceEntity;
}

/// Extension methods for BleDeviceEntity business logic
extension BleDeviceEntityX on BleDeviceEntity {
  /// Calculate signal strength description based on RSSI value
  /// This is business logic that belongs in the domain layer
  String get signalStrengthText {
    if (rssi >= BleConstants.excellentSignalThreshold) {
      return 'Excellent';
    } else if (rssi >= BleConstants.goodSignalThreshold) {
      return 'Good';
    } else if (rssi >= BleConstants.fairSignalThreshold) {
      return 'Fair';
    } else {
      return 'Weak';
    }
  }

  /// Check if this device is a Forma device based on name prefix
  /// This is business logic for device identification
  bool get isFormaDevice {
    return name.startsWith(BleConstants.formaDevicePrefix);
  }

  /// Get battery level display text
  /// This is business logic for battery level presentation
  String get batteryLevelText {
    if (batteryLevel == null) {
      return 'N/A';
    }
    return '$batteryLevel%';
  }

  /// Check if battery level is available
  bool get hasBatteryLevel {
    return batteryLevel != null;
  }
}

enum BleConnectionStep {
  disconnected,
  scanning,
  connecting,
  connected,
  disconnecting,
  error,
}

enum BleScanState {
  idle,
  scanning,
  found,

  /// A native scan ran to its end and saw no Forma device (never set on web,
  /// where closing the browser's picker is not a failed scan).
  noResults,

  /// The scan could not start because the OS denied a permission.
  permissionDenied,
  error,
}