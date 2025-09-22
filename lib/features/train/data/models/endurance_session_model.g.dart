// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endurance_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EnduranceSessionModelImpl _$$EnduranceSessionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$EnduranceSessionModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      timestampId: json['timestamp_id'] as String?,
      sessionRating: json['session_rating'] as String?,
      notes: json['notes'] as String?,
      sessionDurationSeconds: (json['session_duration_seconds'] as num).toInt(),
      totalWorkTimeSeconds: (json['total_work_time_seconds'] as num).toInt(),
      leftEffortTotal: (json['left_effort_total'] as num).toDouble(),
      rightEffortTotal: (json['right_effort_total'] as num).toDouble(),
      perRepJson: json['per_rep_json'] as Map<String, dynamic>,
      enduranceProfileSnapshot:
          json['endurance_profile_snapshot'] as Map<String, dynamic>,
      deviceSnapshot: json['device_snapshot'] as Map<String, dynamic>,
      userProfileSnapshot:
          json['user_profile_snapshot'] as Map<String, dynamic>,
      maxPullSnapshot: json['max_pull_snapshot'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$EnduranceSessionModelImplToJson(
        _$EnduranceSessionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'timestamp_id': instance.timestampId,
      'session_rating': instance.sessionRating,
      'notes': instance.notes,
      'session_duration_seconds': instance.sessionDurationSeconds,
      'total_work_time_seconds': instance.totalWorkTimeSeconds,
      'left_effort_total': instance.leftEffortTotal,
      'right_effort_total': instance.rightEffortTotal,
      'per_rep_json': instance.perRepJson,
      'endurance_profile_snapshot': instance.enduranceProfileSnapshot,
      'device_snapshot': instance.deviceSnapshot,
      'user_profile_snapshot': instance.userProfileSnapshot,
      'max_pull_snapshot': instance.maxPullSnapshot,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
