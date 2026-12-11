import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/user_profile_entity.dart';
import '../../../../core/utils/stored_time.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

// Helper function for converting int or bool to bool
bool _boolFromIntOrBool(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  return false;
}

// Helper function for converting bool to int for database storage
int _boolToInt(bool value) {
  return value ? 1 : 0;
}

@freezed
class UserProfileModel with _$UserProfileModel {
  const factory UserProfileModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    String? username,
    @JsonKey(name: 'profile_picture_url') String? profilePictureUrl,
    @JsonKey(name: 'date_of_birth') required DateTime dateOfBirth,
    @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool, toJson: _boolToInt)
    required bool onboardComplete,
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
        username: username,
        profilePictureUrl: profilePictureUrl,
        dateOfBirth: dateOfBirth,
        onboardComplete: onboardComplete,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static UserProfileModel fromEntity(UserProfileEntity entity) =>
      UserProfileModel(
        id: entity.id,
        userId: entity.userId,
        name: entity.name,
        username: entity.username,
        profilePictureUrl: entity.profilePictureUrl,
        dateOfBirth: entity.dateOfBirth,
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
        throw Exception(
            'Missing or invalid column "$key" in profile row. Available columns: ${row.keys.toList()}');
      }
    }

    // Dates are never substituted with "now": a missing one is an error.
    String requiredText(String key) {
      final value = safeGet<String>(key);
      if (value == null) {
        throw FormatException('Profile row has no "$key" value');
      }
      return value;
    }

    return UserProfileModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      name: safeGet<String>('name') ?? '',
      username: safeGet<String>('username'),
      profilePictureUrl: safeGet<String>('profile_picture_url'),
      dateOfBirth: DateTime.parse(requiredText('date_of_birth')),
      onboardComplete: (safeGet<int>('onboard_complete') ?? 0) == 1,
      createdAt: StoredTime.parseUtcInstant(requiredText('created_at')),
      updatedAt: StoredTime.parseUtcInstant(requiredText('updated_at')),
    );
  }
}
