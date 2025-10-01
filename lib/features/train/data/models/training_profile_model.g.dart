// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrainingProfileModelImpl _$$TrainingProfileModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TrainingProfileModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      deviceId: json['device_id'] as String,
      targetPowerMode: json['target_power_mode'] as String,
      repetitionsJson: json['repetitions_json'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$TrainingProfileModelImplToJson(
        _$TrainingProfileModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'device_id': instance.deviceId,
      'target_power_mode': instance.targetPowerMode,
      'repetitions_json': instance.repetitionsJson,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
