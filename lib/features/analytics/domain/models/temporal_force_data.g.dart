// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temporal_force_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TemporalForceDataImpl _$$TemporalForceDataImplFromJson(
        Map<String, dynamic> json) =>
    _$TemporalForceDataImpl(
      timestampMs: (json['timestampMs'] as num).toDouble(),
      hand: $enumDecode(_$HandSelectionEnumMap, json['hand']),
      force: (json['force'] as num).toDouble(),
    );

Map<String, dynamic> _$$TemporalForceDataImplToJson(
        _$TemporalForceDataImpl instance) =>
    <String, dynamic>{
      'timestampMs': instance.timestampMs,
      'hand': _$HandSelectionEnumMap[instance.hand]!,
      'force': instance.force,
    };

const _$HandSelectionEnumMap = {
  HandSelection.left: 'left',
  HandSelection.right: 'right',
};

_$RestPeriodDataImpl _$$RestPeriodDataImplFromJson(Map<String, dynamic> json) =>
    _$RestPeriodDataImpl(
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
    );

Map<String, dynamic> _$$RestPeriodDataImplToJson(
        _$RestPeriodDataImpl instance) =>
    <String, dynamic>{
      'durationSeconds': instance.durationSeconds,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
    };

_$TemporalDataSummaryImpl _$$TemporalDataSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$TemporalDataSummaryImpl(
      totalDataPoints: (json['totalDataPoints'] as num).toInt(),
      leftDataPoints: (json['leftDataPoints'] as num).toInt(),
      rightDataPoints: (json['rightDataPoints'] as num).toInt(),
      maxLeft: (json['maxLeft'] as num?)?.toDouble(),
      maxRight: (json['maxRight'] as num?)?.toDouble(),
      avgLeft: (json['avgLeft'] as num?)?.toDouble(),
      avgRight: (json['avgRight'] as num?)?.toDouble(),
      durationMs: (json['durationMs'] as num).toDouble(),
      restPeriods: (json['restPeriods'] as List<dynamic>?)
              ?.map((e) => RestPeriodData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      totalRestSeconds: (json['totalRestSeconds'] as num?)?.toInt() ?? 0,
      effortPeriods: (json['effortPeriods'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$TemporalDataSummaryImplToJson(
        _$TemporalDataSummaryImpl instance) =>
    <String, dynamic>{
      'totalDataPoints': instance.totalDataPoints,
      'leftDataPoints': instance.leftDataPoints,
      'rightDataPoints': instance.rightDataPoints,
      'maxLeft': instance.maxLeft,
      'maxRight': instance.maxRight,
      'avgLeft': instance.avgLeft,
      'avgRight': instance.avgRight,
      'durationMs': instance.durationMs,
      'restPeriods': instance.restPeriods,
      'totalRestSeconds': instance.totalRestSeconds,
      'effortPeriods': instance.effortPeriods,
    };
