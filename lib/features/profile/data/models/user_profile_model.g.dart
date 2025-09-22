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
      username: json['username'] as String?,
      profilePictureUrl: json['profile_picture_url'] as String?,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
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
      'username': instance.username,
      'profile_picture_url': instance.profilePictureUrl,
      'date_of_birth': instance.dateOfBirth.toIso8601String(),
      'onboard_complete': _boolToInt(instance.onboardComplete),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
