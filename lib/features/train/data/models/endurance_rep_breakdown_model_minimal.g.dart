// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_rep_breakdown_model_minimal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EnduranceRepBreakdownModelMinimalImpl
    _$$EnduranceRepBreakdownModelMinimalImplFromJson(
            Map<String, dynamic> json) =>
        _$EnduranceRepBreakdownModelMinimalImpl(
          id: json['id'] as String,
          userId: json['user_id'] as String,
          enduranceSessionId: json['endurance_session_id'] as String,
          hand: json['hand'] as String,
          setNumber: (json['set_number'] as num).toInt(),
          repInSetNumber: (json['rep_in_set_number'] as num).toInt(),
          compressedTemporalData: json['compressed_temporal_data'] as String,
          createdAt: json['created_at'] as String,
          updatedAt: json['updated_at'] as String,
        );

Map<String, dynamic> _$$EnduranceRepBreakdownModelMinimalImplToJson(
        _$EnduranceRepBreakdownModelMinimalImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'endurance_session_id': instance.enduranceSessionId,
      'hand': instance.hand,
      'set_number': instance.setNumber,
      'rep_in_set_number': instance.repInSetNumber,
      'compressed_temporal_data': instance.compressedTemporalData,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
