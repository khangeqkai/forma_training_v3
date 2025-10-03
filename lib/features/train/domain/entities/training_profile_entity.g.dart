// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_profile_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrainingProfileEntityImpl _$$TrainingProfileEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$TrainingProfileEntityImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      deviceId: json['deviceId'] as String,
      targetPowerMode:
          $enumDecode(_$TargetPowerModeEnumMap, json['targetPowerMode']),
      repetitions: (json['repetitions'] as List<dynamic>)
          .map((e) => RepetitionEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$TrainingProfileEntityImplToJson(
        _$TrainingProfileEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'deviceId': instance.deviceId,
      'targetPowerMode': instance.targetPowerMode,
      'repetitions': instance.repetitions,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$TargetPowerModeEnumMap = {
  TargetPowerMode.percentMaxPull: 'percentMaxPull',
  TargetPowerMode.manual: 'manual',
  TargetPowerMode.percentTodaysMaxPull: 'percentTodaysMaxPull',
};
