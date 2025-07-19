import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/ble_device_entity.dart';

part 'ble_device_model.freezed.dart';
part 'ble_device_model.g.dart';

@freezed
class BleDeviceModel with _$BleDeviceModel {
  const factory BleDeviceModel({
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
  }) = _BleDeviceModel;

  factory BleDeviceModel.fromJson(Map<String, dynamic> json) =>
      _$BleDeviceModelFromJson(json);
}

extension BleDeviceModelExt on BleDeviceModel {
  BleDeviceEntity toEntity() {
    return BleDeviceEntity(
      id: id,
      name: name,
      platformName: platformName,
      rssi: rssi,
      isConnectable: isConnectable,
      isConnected: isConnected,
      serviceUuids: serviceUuids,
      lastSeen: lastSeen,
      manufacturerData: manufacturerData,
      batteryLevel: batteryLevel,
    );
  }
}

extension BleDeviceEntityExt on BleDeviceEntity {
  BleDeviceModel toModel() {
    return BleDeviceModel(
      id: id,
      name: name,
      platformName: platformName,
      rssi: rssi,
      isConnectable: isConnectable,
      isConnected: isConnected,
      serviceUuids: serviceUuids,
      lastSeen: lastSeen,
      manufacturerData: manufacturerData,
      batteryLevel: batteryLevel,
    );
  }
}