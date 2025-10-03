// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_rep_breakdown_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EnduranceRepBreakdownModelImpl _$$EnduranceRepBreakdownModelImplFromJson(
        Map<String, dynamic> json) =>
    _$EnduranceRepBreakdownModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      enduranceSessionId: json['endurance_session_id'] as String,
      repSequenceNumber: (json['rep_sequence_number'] as num).toInt(),
      hand: json['hand'] as String,
      setNumber: (json['set_number'] as num).toInt(),
      repInSetNumber: (json['rep_in_set_number'] as num).toInt(),
      startSampleIndex: (json['start_sample_index'] as num).toInt(),
      endSampleIndex: (json['end_sample_index'] as num).toInt(),
      sampleCount: (json['sample_count'] as num).toInt(),
      endingType: json['ending_type'] as String,
      repDurationMs: (json['rep_duration_ms'] as num).toInt(),
      workTimeMs: (json['work_time_ms'] as num?)?.toInt(),
      maxForce: (json['max_force'] as num).toDouble(),
      avgForce: (json['avg_force'] as num).toDouble(),
      forceStdDev: (json['force_std_dev'] as num?)?.toDouble(),
      timeInZone: (json['time_in_zone'] as num?)?.toDouble(),
      eventCount: (json['event_count'] as num).toInt(),
      compressedTemporalData: json['compressed_temporal_data'] as String,
      compressionRatio: (json['compression_ratio'] as num).toDouble(),
      startTimestamp: json['start_timestamp'] as String,
      endTimestamp: json['end_timestamp'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      analysisMetadata: json['analysis_metadata'] as String?,
    );

Map<String, dynamic> _$$EnduranceRepBreakdownModelImplToJson(
        _$EnduranceRepBreakdownModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'endurance_session_id': instance.enduranceSessionId,
      'rep_sequence_number': instance.repSequenceNumber,
      'hand': instance.hand,
      'set_number': instance.setNumber,
      'rep_in_set_number': instance.repInSetNumber,
      'start_sample_index': instance.startSampleIndex,
      'end_sample_index': instance.endSampleIndex,
      'sample_count': instance.sampleCount,
      'ending_type': instance.endingType,
      'rep_duration_ms': instance.repDurationMs,
      'work_time_ms': instance.workTimeMs,
      'max_force': instance.maxForce,
      'avg_force': instance.avgForce,
      'force_std_dev': instance.forceStdDev,
      'time_in_zone': instance.timeInZone,
      'event_count': instance.eventCount,
      'compressed_temporal_data': instance.compressedTemporalData,
      'compression_ratio': instance.compressionRatio,
      'start_timestamp': instance.startTimestamp,
      'end_timestamp': instance.endTimestamp,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'analysis_metadata': instance.analysisMetadata,
    };
