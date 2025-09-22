// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BleDeviceModelImpl _$$BleDeviceModelImplFromJson(Map<String, dynamic> json) =>
    _$BleDeviceModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      platformName: json['platformName'] as String,
      rssi: (json['rssi'] as num).toInt(),
      isConnectable: json['isConnectable'] as bool,
      isConnected: json['isConnected'] as bool,
      serviceUuids: (json['serviceUuids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      lastSeen: json['lastSeen'] == null
          ? null
          : DateTime.parse(json['lastSeen'] as String),
      manufacturerData: json['manufacturerData'] as Map<String, dynamic>?,
      batteryLevel: (json['batteryLevel'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$BleDeviceModelImplToJson(
        _$BleDeviceModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'platformName': instance.platformName,
      'rssi': instance.rssi,
      'isConnectable': instance.isConnectable,
      'isConnected': instance.isConnected,
      'serviceUuids': instance.serviceUuids,
      'lastSeen': instance.lastSeen?.toIso8601String(),
      'manufacturerData': instance.manufacturerData,
      'batteryLevel': instance.batteryLevel,
    };
