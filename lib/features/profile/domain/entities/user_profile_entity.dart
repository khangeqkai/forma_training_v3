import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile_entity.freezed.dart';

@freezed
class UserProfileEntity with _$UserProfileEntity {
  const factory UserProfileEntity({
    required String id,
    required String userId,
    required String name,
    String? username,
    String? profilePictureUrl,
    required DateTime dateOfBirth,
    required bool onboardComplete,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserProfileEntity;

  const UserProfileEntity._();

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }
}

@freezed
class Gender with _$Gender {
  const factory Gender.male() = _Male;
  const factory Gender.female() = _Female;
  const factory Gender.other() = _Other;

  const Gender._();

  String get displayName {
    return when(
      male: () => 'Male',
      female: () => 'Female',
      other: () => 'Other',
    );
  }

  String get value {
    return when(
      male: () => 'male',
      female: () => 'female',
      other: () => 'other',
    );
  }

  static Gender fromString(String value) {
    switch (value.toLowerCase()) {
      case 'male':
        return const Gender.male();
      case 'female':
        return const Gender.female();
      case 'other':
        return const Gender.other();
      default:
        throw ArgumentError('Invalid gender value: $value');
    }
  }
}
