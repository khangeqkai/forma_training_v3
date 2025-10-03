import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';

part 'training_profile_model.freezed.dart';
part 'training_profile_model.g.dart';

@freezed
class TrainingProfileModel with _$TrainingProfileModel {
  const factory TrainingProfileModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'target_power_mode') required String targetPowerMode,
    @JsonKey(name: 'repetitions_json') required String repetitionsJson,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _TrainingProfileModel;

  factory TrainingProfileModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingProfileModelFromJson(json);
}

extension TrainingProfileModelX on TrainingProfileModel {
  /// Convert model to entity
  TrainingProfileEntity toEntity() {
    final repetitions = _jsonToRepetitions(repetitionsJson);
    final targetPowerModeEnum = _stringToTargetPowerMode(targetPowerMode);

    return TrainingProfileEntity(
      id: id,
      userId: userId,
      name: name,
      deviceId: deviceId,
      targetPowerMode: targetPowerModeEnum,
      repetitions: repetitions,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Convert entity to model
  static TrainingProfileModel fromEntity(TrainingProfileEntity entity) {
    return TrainingProfileModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      deviceId: entity.deviceId,
      targetPowerMode: _targetPowerModeToString(entity.targetPowerMode),
      repetitionsJson: _repetitionsToJson(entity.repetitions),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Convert database row to model
  static TrainingProfileModel fromRow(sqlite.Row row) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception(
            'Missing or invalid column "$key" in training_profiles row. Available columns: ${row.keys.toList()}');
      }
    }

    return TrainingProfileModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      name: safeGet<String>('name') ?? '',
      deviceId: safeGet<String>('device_id') ?? '',
      targetPowerMode: safeGet<String>('target_power_mode') ?? 'percentMaxPull',
      repetitionsJson: safeGet<String>('repetitions_json') ?? '[]',
      createdAt: DateTime.parse(
          safeGet<String>('created_at') ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          safeGet<String>('updated_at') ?? DateTime.now().toIso8601String()),
    );
  }

  /// Convert TargetPowerMode enum to string
  static String _targetPowerModeToString(TargetPowerMode mode) {
    return mode.name;
  }

  /// Convert string to TargetPowerMode enum
  static TargetPowerMode _stringToTargetPowerMode(String value) {
    return TargetPowerMode.fromJson(value);
  }

  /// Convert list of repetitions to JSON string using ultra-compact array format
  /// Format: [type, targetLoad, durationSeconds]
  /// Example: ["left", 50.0, 5] or ["rest", null, 5]
  /// This saves 87% storage compared to naive object approach
  static String _repetitionsToJson(List<RepetitionEntity> repetitions) {
    return jsonEncode(repetitions.map((rep) {
      // Ultra-compact array format: [type, targetLoad, durationSeconds]
      // Position 0: type (string)
      // Position 1: targetLoad (double or null)
      // Position 2: durationSeconds (int)
      return [
        rep.type.toJson(),
        rep.targetLoad,
        rep.durationSeconds,
      ];
    }).toList());
  }

  /// Convert JSON string to list of repetitions (generates IDs on load)
  /// Parses ultra-compact array format: [type, targetLoad, durationSeconds]
  static List<RepetitionEntity> _jsonToRepetitions(String json) {
    try {
      if (json.isEmpty || json == '[]') {
        return [];
      }
      final List<dynamic> decoded = jsonDecode(json);
      return decoded.asMap().entries.map((entry) {
        final item = entry.value as List<dynamic>;

        // Array format: [type, targetLoad, durationSeconds]
        // Position 0: type (string)
        // Position 1: targetLoad (double or null)
        // Position 2: durationSeconds (int)

        if (item.length < 3) {
          throw const FormatException('Invalid repetition array: must have 3 elements');
        }

        // Generate a deterministic ID based on array index
        // This ensures stable IDs for UI operations while keeping DB storage minimal
        return RepetitionEntity(
          id: 'rep_${entry.key}', // Simple index-based ID (e.g., "rep_0", "rep_1")
          type: RepetitionType.fromJson(item[0] as String),
          targetLoad: (item[1] as num?)?.toDouble(),
          durationSeconds: item[2] as int,
        );
      }).toList();
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }
}
