// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserProfileModelImpl _$$UserProfileModelImplFromJson(
        Map<String, dynamic> json) =>
    _$UserProfileModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String,
      weightKg: (json['weight_kg'] as num).toDouble(),
      heightCm: (json['height_cm'] as num).toDouble(),
      boulderingScale: json['bouldering_scale'] as String?,
      boulderingGrade: json['bouldering_grade'] as String?,
      sportClimbingScale: json['sport_climbing_scale'] as String?,
      sportClimbingGrade: json['sport_climbing_grade'] as String?,
      onboardComplete: _boolFromIntOrBool(json['onboard_complete']),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$UserProfileModelImplToJson(
        _$UserProfileModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'date_of_birth': instance.dateOfBirth.toIso8601String(),
      'gender': instance.gender,
      'weight_kg': instance.weightKg,
      'height_cm': instance.heightCm,
      'bouldering_scale': instance.boulderingScale,
      'bouldering_grade': instance.boulderingGrade,
      'sport_climbing_scale': instance.sportClimbingScale,
      'sport_climbing_grade': instance.sportClimbingGrade,
      'onboard_complete': instance.onboardComplete,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
