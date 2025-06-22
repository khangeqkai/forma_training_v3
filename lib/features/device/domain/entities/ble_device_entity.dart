import 'package:freezed_annotation/freezed_annotation.dart';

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
  }) = _BleDeviceEntity;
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
  error,
}