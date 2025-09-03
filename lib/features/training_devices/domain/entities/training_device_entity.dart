import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';

part 'training_device_entity.freezed.dart';

@freezed
class TrainingDeviceEntity with _$TrainingDeviceEntity {
  const factory TrainingDeviceEntity({
    required String id,
    required String userId,
    required double sizeMm,
    required String nickname,
    required Color color,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TrainingDeviceEntity;

  const TrainingDeviceEntity._();

  /// Standard training device available to all users (hard-coded, not stored in database)
  /// Uses a fixed UUID that can be consistently referenced across sessions and profiles
  static TrainingDeviceEntity get standardDevice => TrainingDeviceEntity(
    id: '00000000-0000-0000-0000-000000000001', // Fixed UUID for standard device
    userId: '',
    sizeMm: 20.0,
    nickname: 'Due True Edge',
    color: const Color(0xFF4CAF50), // Green color
    createdAt: DateTime.utc(2000, 1, 1),
    updatedAt: DateTime.utc(2000, 1, 1),
  );

  /// Validates if the size is within acceptable range (1-150mm)
  bool get isSizeValid => sizeMm >= 1.0 && sizeMm <= 150.0;

  /// Gets the valid size range
  Map<String, double> get sizeRange => {'min': 1.0, 'max': 150.0};

  /// Validates if the nickname is within character limit
  bool get isNicknameValid => nickname.trim().isNotEmpty && nickname.length <= 32;

  /// Gets a hex string representation of the color
  String get colorHex {
    final a = ((color.a * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    final r = ((color.r * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    final g = ((color.g * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    final b = ((color.b * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    return '#$a$r$g$b'.toUpperCase();
  }

  /// Creates a display string for the device
  String get displayString => '$nickname (${sizeMm.toInt()}mm)';
}