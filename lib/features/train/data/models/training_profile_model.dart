import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../../../core/utils/stored_time.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import 'set_model.dart';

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
    @JsonKey(name: 'sets_json') required String setsJson,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _TrainingProfileModel;

  factory TrainingProfileModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingProfileModelFromJson(json);
}

extension TrainingProfileModelX on TrainingProfileModel {
  /// Convert model to entity
  TrainingProfileEntity toEntity() {
    final sets = SetModel.jsonStringToSets(setsJson);
    final targetPowerModeEnum = _stringToTargetPowerMode(targetPowerMode);

    return TrainingProfileEntity(
      id: id,
      userId: userId,
      name: name,
      deviceId: deviceId,
      targetPowerMode: targetPowerModeEnum,
      sets: sets,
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
      setsJson: SetModel.setsToJsonString(entity.sets),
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

    // Every column is required: a workout missing one can't be trained
    // as it was written, so it is reported, never filled in.
    String required(String key) {
      final value = safeGet<String>(key);
      if (value == null) {
        throw FormatException(
            'Workout ${row['id'] ?? '(no id)'} has no $key');
      }
      return value;
    }

    return TrainingProfileModel(
      id: required('id'),
      userId: required('user_id'),
      name: required('name'),
      deviceId: required('device_id'),
      targetPowerMode: required('target_power_mode'),
      setsJson: required('sets_json'),
      // UTC instants (SQLite datetime() or the server's ISO form)
      createdAt: StoredTime.parseUtcInstant(required('created_at')),
      updatedAt: StoredTime.parseUtcInstant(required('updated_at')),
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
}
