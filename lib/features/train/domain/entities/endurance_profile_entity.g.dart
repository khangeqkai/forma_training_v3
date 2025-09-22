// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_profile_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SetConfigImpl _$$SetConfigImplFromJson(Map<String, dynamic> json) =>
    _$SetConfigImpl(
      reps: (json['reps'] as num).toInt(),
      power: (json['power'] as num).toInt(),
    );

Map<String, dynamic> _$$SetConfigImplToJson(_$SetConfigImpl instance) =>
    <String, dynamic>{
      'reps': instance.reps,
      'power': instance.power,
    };

_$EnduranceProfileEntityImpl _$$EnduranceProfileEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$EnduranceProfileEntityImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      workDurationSeconds: (json['workDurationSeconds'] as num).toInt(),
      restDurationSeconds: (json['restDurationSeconds'] as num).toInt(),
      setsConfig: (json['setsConfig'] as List<dynamic>)
          .map((e) => SetConfig.fromJson(e as Map<String, dynamic>))
          .toList(),
      restBetweenSetsSeconds:
          (json['restBetweenSetsSeconds'] as num?)?.toInt() ?? 300,
      targetHands:
          $enumDecodeNullable(_$TargetHandsEnumMap, json['targetHands']) ??
              TargetHands.both,
      powerMode: $enumDecodeNullable(_$PowerModeEnumMap, json['powerMode']) ??
          PowerMode.percentMaxPull,
      iconName: json['iconName'] as String?,
      isDefault: json['isDefault'] as bool? ?? true,
      preferredDeviceId: json['preferredDeviceId'] as String?,
      outOfZoneGracePeriodSeconds:
          (json['outOfZoneGracePeriodSeconds'] as num?)?.toInt() ?? 3,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$EnduranceProfileEntityImplToJson(
        _$EnduranceProfileEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'workDurationSeconds': instance.workDurationSeconds,
      'restDurationSeconds': instance.restDurationSeconds,
      'setsConfig': instance.setsConfig,
      'restBetweenSetsSeconds': instance.restBetweenSetsSeconds,
      'targetHands': _$TargetHandsEnumMap[instance.targetHands]!,
      'powerMode': _$PowerModeEnumMap[instance.powerMode]!,
      'iconName': instance.iconName,
      'isDefault': instance.isDefault,
      'preferredDeviceId': instance.preferredDeviceId,
      'outOfZoneGracePeriodSeconds': instance.outOfZoneGracePeriodSeconds,
      'order': instance.order,
    };

const _$TargetHandsEnumMap = {
  TargetHands.left: 'left',
  TargetHands.both: 'both',
  TargetHands.right: 'right',
};

const _$PowerModeEnumMap = {
  PowerMode.percentMaxPull: 'percentMaxPull',
  PowerMode.percentAverageMaxPull: 'percentAverageMaxPull',
  PowerMode.percentTodaysMaxPull: 'percentTodaysMaxPull',
  PowerMode.manual: 'manual',
};
