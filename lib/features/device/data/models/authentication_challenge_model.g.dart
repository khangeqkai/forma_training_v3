// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authentication_challenge_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthenticationChallengeModelImpl _$$AuthenticationChallengeModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AuthenticationChallengeModelImpl(
      deviceId: json['deviceId'] as String,
      type: json['type'] as String,
      challenge: json['challenge'] as String,
      timestamp: json['timestamp'] as String,
      response: json['response'] as String?,
      deviceIdBytes: json['deviceIdBytes'] as String?,
      isValid: json['isValid'] as bool? ?? false,
      isProcessed: json['isProcessed'] as bool? ?? false,
      error: json['error'] as String?,
    );

Map<String, dynamic> _$$AuthenticationChallengeModelImplToJson(
        _$AuthenticationChallengeModelImpl instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'type': instance.type,
      'challenge': instance.challenge,
      'timestamp': instance.timestamp,
      'response': instance.response,
      'deviceIdBytes': instance.deviceIdBytes,
      'isValid': instance.isValid,
      'isProcessed': instance.isProcessed,
      'error': instance.error,
    };
