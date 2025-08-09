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
    };
