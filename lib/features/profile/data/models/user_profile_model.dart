import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/user_profile_entity.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

// Helper function for converting int or bool to bool
bool _boolFromIntOrBool(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  return false;
}

@freezed
class UserProfileModel with _$UserProfileModel {
  const factory UserProfileModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    @JsonKey(name: 'date_of_birth') required DateTime dateOfBirth,
    required String gender,
    @JsonKey(name: 'weight_kg') required double weightKg,
    @JsonKey(name: 'height_cm') required double heightCm,
    // Dual climbing grade fields
    @JsonKey(name: 'bouldering_scale') String? boulderingScale,
    @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
    @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
    @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
    @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool) required bool onboardComplete,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _UserProfileModel;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => 
      _$UserProfileModelFromJson(json);
}

extension UserProfileModelX on UserProfileModel {
  UserProfileEntity toEntity() => UserProfileEntity(
    id: id,
    userId: userId,
    name: name,
    dateOfBirth: dateOfBirth,
    gender: Gender.fromString(gender),
    weightKg: weightKg,
    heightCm: heightCm,
    // Dual climbing grade fields
    boulderingScale: boulderingScale,
    boulderingGrade: boulderingGrade,
    sportClimbingScale: sportClimbingScale,
    sportClimbingGrade: sportClimbingGrade,
    onboardComplete: onboardComplete,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  static UserProfileModel fromEntity(UserProfileEntity entity) => UserProfileModel(
    id: entity.id,
    userId: entity.userId,
    name: entity.name,
    dateOfBirth: entity.dateOfBirth,
    gender: entity.gender.value,
    weightKg: entity.weightKg,
    heightCm: entity.heightCm,
    // Dual climbing grade fields
    boulderingScale: entity.boulderingScale,
    boulderingGrade: entity.boulderingGrade,
    sportClimbingScale: entity.sportClimbingScale,
    sportClimbingGrade: entity.sportClimbingGrade,
    onboardComplete: entity.onboardComplete,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
  );

  static UserProfileModel fromRow(sqlite.Row row) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception('Missing or invalid column "$key" in profile row. Available columns: ${row.keys.toList()}');
      }
    }
    
    return UserProfileModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      name: safeGet<String>('name') ?? '',
      dateOfBirth: DateTime.parse(safeGet<String>('date_of_birth') ?? DateTime.now().toIso8601String()),
      gender: safeGet<String>('gender') ?? '',
      weightKg: (safeGet<num>('weight_kg') ?? 70.0).toDouble(),
      heightCm: (safeGet<num>('height_cm') ?? 170.0).toDouble(),
      // Dual climbing grade fields
      boulderingScale: safeGet<String>('bouldering_scale'),
      boulderingGrade: safeGet<String>('bouldering_grade'),
      sportClimbingScale: safeGet<String>('sport_climbing_scale'),
      sportClimbingGrade: safeGet<String>('sport_climbing_grade'),
      onboardComplete: (safeGet<int>('onboard_complete') ?? 0) == 1,
      createdAt: DateTime.parse(safeGet<String>('created_at') ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(safeGet<String>('updated_at') ?? DateTime.now().toIso8601String()),
    );
  }
}