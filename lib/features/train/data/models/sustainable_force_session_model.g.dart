// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sustainable_force_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SustainableForceSessionModelImpl _$$SustainableForceSessionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SustainableForceSessionModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sessionRating: json['session_rating'] as String,
      deviceId: json['device_id'] as String?,
      deviceName: json['device_name'] as String?,
      deviceSizeMm: (json['device_size_mm'] as num?)?.toDouble(),
      deviceColorHex: json['device_color_hex'] as String?,
      notes: json['notes'] as String?,
      currentWeight: (json['current_weight'] as num?)?.toDouble(),
      boulderingScale: json['bouldering_scale'] as String?,
      boulderingGrade: json['bouldering_grade'] as String?,
      sportClimbingScale: json['sport_climbing_scale'] as String?,
      sportClimbingGrade: json['sport_climbing_grade'] as String?,
      maxPullLeft: (json['max_pull_left'] as num).toDouble(),
      maxPullRight: (json['max_pull_right'] as num).toDouble(),
      workloadLeft: (json['workload_left'] as num).toDouble(),
      workloadRight: (json['workload_right'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$SustainableForceSessionModelImplToJson(
        _$SustainableForceSessionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'session_rating': instance.sessionRating,
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'device_size_mm': instance.deviceSizeMm,
      'device_color_hex': instance.deviceColorHex,
      'notes': instance.notes,
      'current_weight': instance.currentWeight,
      'bouldering_scale': instance.boulderingScale,
      'bouldering_grade': instance.boulderingGrade,
      'sport_climbing_scale': instance.sportClimbingScale,
      'sport_climbing_grade': instance.sportClimbingGrade,
      'max_pull_left': instance.maxPullLeft,
      'max_pull_right': instance.maxPullRight,
      'workload_left': instance.workloadLeft,
      'workload_right': instance.workloadRight,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
