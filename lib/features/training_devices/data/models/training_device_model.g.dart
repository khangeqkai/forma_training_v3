// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrainingDeviceModelImpl _$$TrainingDeviceModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TrainingDeviceModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sizeMm: (json['size_mm'] as num).toDouble(),
      nickname: json['nickname'] as String,
      colorHex: json['color_hex'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDefault: json['is_default'] as bool? ?? false,
    );

Map<String, dynamic> _$$TrainingDeviceModelImplToJson(
        _$TrainingDeviceModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'size_mm': instance.sizeMm,
      'nickname': instance.nickname,
      'color_hex': instance.colorHex,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'is_default': instance.isDefault,
    };
