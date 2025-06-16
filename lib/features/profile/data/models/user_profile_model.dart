import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_profile_entity.dart';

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
    onboardComplete: entity.onboardComplete,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
  );
}