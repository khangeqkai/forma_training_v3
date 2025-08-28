// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EnduranceProfileModelImpl _$$EnduranceProfileModelImplFromJson(
        Map<String, dynamic> json) =>
    _$EnduranceProfileModelImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      workDurationSeconds: (json['workDurationSeconds'] as num).toInt(),
      restDurationSeconds: (json['restDurationSeconds'] as num).toInt(),
      setsConfigJson: json['setsConfigJson'] as String,
      restBetweenSetsSeconds:
          (json['restBetweenSetsSeconds'] as num?)?.toInt() ?? 300,
      targetHands: json['targetHands'] as String? ?? 'both',
      powerMode: json['powerMode'] as String? ?? 'percentMaxPull',
      iconName: json['iconName'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      preferredDeviceId: json['preferredDeviceId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$EnduranceProfileModelImplToJson(
        _$EnduranceProfileModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'workDurationSeconds': instance.workDurationSeconds,
      'restDurationSeconds': instance.restDurationSeconds,
      'setsConfigJson': instance.setsConfigJson,
      'restBetweenSetsSeconds': instance.restBetweenSetsSeconds,
      'targetHands': instance.targetHands,
      'powerMode': instance.powerMode,
      'iconName': instance.iconName,
      'isDefault': instance.isDefault,
      'preferredDeviceId': instance.preferredDeviceId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
