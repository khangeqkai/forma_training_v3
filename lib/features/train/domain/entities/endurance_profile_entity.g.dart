// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_profile_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EnduranceProfileEntityImpl _$$EnduranceProfileEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$EnduranceProfileEntityImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      maxPowerPercentage: (json['maxPowerPercentage'] as num).toInt(),
      workDurationSeconds: (json['workDurationSeconds'] as num).toInt(),
      restDurationSeconds: (json['restDurationSeconds'] as num).toInt(),
      reps: (json['reps'] as num).toInt(),
      sets: (json['sets'] as num).toInt(),
      restBetweenSetsSeconds:
          (json['restBetweenSetsSeconds'] as num?)?.toInt() ?? 300,
      targetHands:
          $enumDecodeNullable(_$TargetHandsEnumMap, json['targetHands']) ??
              TargetHands.both,
      powerMode: $enumDecodeNullable(_$PowerModeEnumMap, json['powerMode']) ??
          PowerMode.percentMaxPull,
      manualPowerKg: (json['manualPowerKg'] as num?)?.toInt() ?? 20,
      isDefault: json['isDefault'] as bool? ?? true,
    );

Map<String, dynamic> _$$EnduranceProfileEntityImplToJson(
        _$EnduranceProfileEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'maxPowerPercentage': instance.maxPowerPercentage,
      'workDurationSeconds': instance.workDurationSeconds,
      'restDurationSeconds': instance.restDurationSeconds,
      'reps': instance.reps,
      'sets': instance.sets,
      'restBetweenSetsSeconds': instance.restBetweenSetsSeconds,
      'targetHands': _$TargetHandsEnumMap[instance.targetHands]!,
      'powerMode': _$PowerModeEnumMap[instance.powerMode]!,
      'manualPowerKg': instance.manualPowerKg,
      'isDefault': instance.isDefault,
    };

const _$TargetHandsEnumMap = {
  TargetHands.left: 'left',
  TargetHands.right: 'right',
  TargetHands.both: 'both',
};

const _$PowerModeEnumMap = {
  PowerMode.percentMaxPull: 'percentMaxPull',
  PowerMode.percentAverageMaxPull: 'percentAverageMaxPull',
  PowerMode.percentTodaysMaxPull: 'percentTodaysMaxPull',
  PowerMode.manual: 'manual',
};
