// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authentication_state_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthenticationStateModelImpl _$$AuthenticationStateModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AuthenticationStateModelImpl(
      deviceId: json['deviceId'] as String,
      authStateValue: (json['authStateValue'] as num).toInt(),
      startTime: json['startTime'] as String,
      completionTime: json['completionTime'] as String?,
      error: json['error'] as String?,
      isInProgress: json['isInProgress'] as bool? ?? false,
      hasAppAuthenticated: json['hasAppAuthenticated'] as bool? ?? false,
      hasDeviceAuthenticated: json['hasDeviceAuthenticated'] as bool? ?? false,
      phase1Attempts: (json['phase1Attempts'] as num?)?.toInt() ?? 0,
      phase2Attempts: (json['phase2Attempts'] as num?)?.toInt() ?? 0,
      lastAttemptTime: json['lastAttemptTime'] as String?,
    );

Map<String, dynamic> _$$AuthenticationStateModelImplToJson(
        _$AuthenticationStateModelImpl instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'authStateValue': instance.authStateValue,
      'startTime': instance.startTime,
      'completionTime': instance.completionTime,
      'error': instance.error,
      'isInProgress': instance.isInProgress,
      'hasAppAuthenticated': instance.hasAppAuthenticated,
      'hasDeviceAuthenticated': instance.hasDeviceAuthenticated,
      'phase1Attempts': instance.phase1Attempts,
      'phase2Attempts': instance.phase2Attempts,
      'lastAttemptTime': instance.lastAttemptTime,
    };
