import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile_entity.freezed.dart';

@freezed
class UserProfileEntity with _$UserProfileEntity {
  const factory UserProfileEntity({
    required String id,
    required String userId,
    required String name,
    required DateTime dateOfBirth,
    required Gender gender,
    required double weightKg,
    required double heightCm,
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

  double get weightLbs => weightKg * 2.20462;

  double get heightFt => heightCm / 30.48;

  int get heightFtWhole => heightFt.floor();

  double get heightInches => (heightFt - heightFtWhole) * 12;

  String get heightImperialDisplay {
    final ft = heightFtWhole;
    final inches = heightInches.round();
    return "$ft' $inches\"";
  }

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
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