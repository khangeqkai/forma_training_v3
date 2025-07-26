import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import 'package:flutter/material.dart';
import '../../domain/entities/training_device_entity.dart';

part 'training_device_model.freezed.dart';
part 'training_device_model.g.dart';

@freezed
class TrainingDeviceModel with _$TrainingDeviceModel {
  const factory TrainingDeviceModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'size_mm') required double sizeMm,
    required String nickname,
    @JsonKey(name: 'color_hex') required String colorHex,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'is_default') @Default(false) bool isDefault,
  }) = _TrainingDeviceModel;

  factory TrainingDeviceModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingDeviceModelFromJson(json);
}

extension TrainingDeviceModelX on TrainingDeviceModel {
  TrainingDeviceEntity toEntity() => TrainingDeviceEntity(
        id: id,
        userId: userId,
        sizeMm: sizeMm,
        nickname: nickname,
        color: _colorFromHex(colorHex),
        createdAt: createdAt,
        updatedAt: updatedAt,
        isDefault: isDefault,
      );

  static TrainingDeviceModel fromEntity(TrainingDeviceEntity entity) =>
      TrainingDeviceModel(
        id: entity.id,
        userId: entity.userId,
        sizeMm: entity.sizeMm,
        nickname: entity.nickname,
        colorHex: entity.colorHex,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        isDefault: entity.isDefault,
      );

  static TrainingDeviceModel fromRow(sqlite.Row row) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception(
            'Missing or invalid column "$key" in training_devices row. Available columns: ${row.keys.toList()}');
      }
    }

    return TrainingDeviceModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      sizeMm: (safeGet<num>('size_mm') ?? 10.0).toDouble(),
      nickname: safeGet<String>('nickname') ?? '',
      colorHex: safeGet<String>('color_hex') ?? '#FF2196F3',
      createdAt: DateTime.parse(
          safeGet<String>('created_at') ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          safeGet<String>('updated_at') ?? DateTime.now().toIso8601String()),
      isDefault: (safeGet<int>('is_default') ?? 0) == 1,
    );
  }
}

/// Helper function to convert hex string to Color
Color _colorFromHex(String hex) {
  hex = hex.replaceAll('#', ''); // Remove # if present
  if (hex.length == 6) {
    hex = 'FF$hex'; // Add alpha if missing (fully opaque)
  } else if (hex.length != 8) {
    // Invalid hex, return default color
    return const Color(0xFF2196F3);
  }
  return Color(int.parse(hex, radix: 16));
}