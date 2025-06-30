// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authentication_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthenticationSessionModelImpl _$$AuthenticationSessionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AuthenticationSessionModelImpl(
      deviceId: json['deviceId'] as String,
      sessionId: json['sessionId'] as String,
      startTime: json['startTime'] as String,
      lastActivityTime: json['lastActivityTime'] as String?,
      deviceIdBytes: json['deviceIdBytes'] as String,
      deviceChallenge: json['deviceChallenge'] as String?,
      appChallenge: json['appChallenge'] as String?,
      appResponse: json['appResponse'] as String?,
      deviceResponse: json['deviceResponse'] as String?,
      isActive: json['isActive'] as bool? ?? false,
      isExpired: json['isExpired'] as bool? ?? false,
      deviceName: json['deviceName'] as String?,
      deviceMacAddress: json['deviceMacAddress'] as String?,
    );

Map<String, dynamic> _$$AuthenticationSessionModelImplToJson(
        _$AuthenticationSessionModelImpl instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'sessionId': instance.sessionId,
      'startTime': instance.startTime,
      'lastActivityTime': instance.lastActivityTime,
      'deviceIdBytes': instance.deviceIdBytes,
      'deviceChallenge': instance.deviceChallenge,
      'appChallenge': instance.appChallenge,
      'appResponse': instance.appResponse,
      'deviceResponse': instance.deviceResponse,
      'isActive': instance.isActive,
      'isExpired': instance.isExpired,
      'deviceName': instance.deviceName,
      'deviceMacAddress': instance.deviceMacAddress,
    };
