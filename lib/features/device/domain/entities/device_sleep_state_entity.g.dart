// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_sleep_state_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DeviceSleepStateImpl _$$DeviceSleepStateImplFromJson(
        Map<String, dynamic> json) =>
    _$DeviceSleepStateImpl(
      deviceSleepTimer:
          Duration(microseconds: (json['deviceSleepTimer'] as num).toInt()),
      stopCommandTimestamp:
          DateTime.parse(json['stopCommandTimestamp'] as String),
      isBackButtonAvailable: json['isBackButtonAvailable'] as bool,
      remainingBackButtonTime: Duration(
          microseconds: (json['remainingBackButtonTime'] as num).toInt()),
      allowedBackButtonWindow: Duration(
          microseconds: (json['allowedBackButtonWindow'] as num).toInt()),
    );

Map<String, dynamic> _$$DeviceSleepStateImplToJson(
        _$DeviceSleepStateImpl instance) =>
    <String, dynamic>{
      'deviceSleepTimer': instance.deviceSleepTimer.inMicroseconds,
      'stopCommandTimestamp': instance.stopCommandTimestamp.toIso8601String(),
      'isBackButtonAvailable': instance.isBackButtonAvailable,
      'remainingBackButtonTime':
          instance.remainingBackButtonTime.inMicroseconds,
      'allowedBackButtonWindow':
          instance.allowedBackButtonWindow.inMicroseconds,
    };
