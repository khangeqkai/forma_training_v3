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
      maxPowerPercentage: (json['maxPowerPercentage'] as num).toInt(),
      workDurationSeconds: (json['workDurationSeconds'] as num).toInt(),
      restDurationSeconds: (json['restDurationSeconds'] as num).toInt(),
      reps: (json['reps'] as num).toInt(),
      sets: (json['sets'] as num).toInt(),
      restBetweenSetsSeconds:
          (json['restBetweenSetsSeconds'] as num?)?.toInt() ?? 300,
      targetHands: json['targetHands'] as String? ?? 'both',
      powerMode: json['powerMode'] as String? ?? 'percentMaxPull',
      manualPowerKg: (json['manualPowerKg'] as num?)?.toInt() ?? 20,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$EnduranceProfileModelImplToJson(
        _$EnduranceProfileModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'maxPowerPercentage': instance.maxPowerPercentage,
      'workDurationSeconds': instance.workDurationSeconds,
      'restDurationSeconds': instance.restDurationSeconds,
      'reps': instance.reps,
      'sets': instance.sets,
      'restBetweenSetsSeconds': instance.restBetweenSetsSeconds,
      'targetHands': instance.targetHands,
      'powerMode': instance.powerMode,
      'manualPowerKg': instance.manualPowerKg,
      'isDefault': instance.isDefault,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
