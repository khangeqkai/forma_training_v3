import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/climbing_grade_entity.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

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
    @JsonKey(name: 'climbing_type') String? climbingType,
    @JsonKey(name: 'climbing_scale') String? climbingScale,
    @JsonKey(name: 'climbing_grade') String? climbingGrade,
    @JsonKey(name: 'onboard_complete') required bool onboardComplete,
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
    climbingType: climbingType != null ? ClimbingType.fromString(climbingType!) : null,
    climbingScale: climbingScale,
    climbingGrade: climbingGrade,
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
    climbingType: entity.climbingType?.value,
    climbingScale: entity.climbingScale,
    climbingGrade: entity.climbingGrade,
    onboardComplete: entity.onboardComplete,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
  );

  static UserProfileModel fromRow(sqlite.Row row) => UserProfileModel(
    id: row['id'],
    userId: row['user_id'],
    name: row['name'],
    dateOfBirth: DateTime.parse(row['date_of_birth']),
    gender: row['gender'],
    weightKg: (row['weight_kg'] as num).toDouble(),
    heightCm: (row['height_cm'] as num).toDouble(),
    climbingType: row['climbing_type'],
    climbingScale: row['climbing_scale'],
    climbingGrade: row['climbing_grade'],
    onboardComplete: row['onboard_complete'] == 1,
    createdAt: DateTime.parse(row['created_at']),
    updatedAt: DateTime.parse(row['updated_at']),
  );
}