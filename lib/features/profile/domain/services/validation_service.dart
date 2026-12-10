import '../../../../core/config/defaults.dart';
import '../entities/user_profile_entity.dart';

/// Service for validating onboarding form data
/// Contains all business rules for form validation
class ValidationService {
  static const int minAgeYears = 13;
  static const int maxAgeYears = 120;

  /// The latest birth date allowed today: exactly [minAgeYears] ago. The
  /// date picker and [validateBirthDate] both use it.
  static DateTime latestBirthDate([DateTime? today]) {
    final now = today ?? DateTime.now();
    return DateTime(now.year - minAgeYears, now.month, now.day);
  }

  /// The earliest birth date allowed today.
  static DateTime earliestBirthDate([DateTime? today]) {
    final now = today ?? DateTime.now();
    return DateTime(now.year - maxAgeYears, now.month, now.day);
  }

  /// Validates if the full name is valid
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }

    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters long';
    }

    if (value.trim().length > 50) {
      return 'Name must be less than 50 characters';
    }

    // Letters in any script (with their accents), spaces, hyphens,
    // apostrophes and periods
    final nameRegex = RegExp(r"^[\p{L}\p{M}\s\-'’.]+$", unicode: true);
    if (!nameRegex.hasMatch(value.trim())) {
      return 'Please enter a valid name';
    }

    return null;
  }

  /// Validates if the username is valid
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a username';
    }

    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (value.length > 32) {
      return 'Username must be 32 characters or less';
    }

    // Username rules:
    // 1. Alphanumeric, underscore, and dash only
    // 2. Must start with letter or number
    // 3. No consecutive special characters
    final usernameRegex = RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_-]{2,31}$');
    if (!usernameRegex.hasMatch(value)) {
      return 'Username can only contain letters, numbers, underscore, and dash';
    }

    // Check for consecutive special characters
    if (value.contains(RegExp(r'[_-]{2,}'))) {
      return 'Username cannot have consecutive special characters';
    }

    return null;
  }

  /// Validates if the birth date is valid
  static String? validateBirthDate(DateTime? birthDate) {
    if (birthDate == null) {
      return 'Please select your birth date';
    }

    final now = DateTime.now();
    final day = DateTime(birthDate.year, birthDate.month, birthDate.day);

    if (day.isBefore(earliestBirthDate(now))) {
      return 'Please enter a valid birth date';
    }

    if (day.isAfter(latestBirthDate(now))) {
      return 'You must be at least $minAgeYears years old';
    }

    if (birthDate.isAfter(now)) {
      return 'Birth date cannot be in the future';
    }

    return null;
  }

  /// Validates if the gender is selected
  static String? validateGender(Gender? gender) {
    if (gender == null) {
      return 'Please select your gender';
    }
    return null;
  }

  /// Validates if the height is valid
  static String? validateHeight(double? height, {bool isMetric = true}) {
    if (height == null) {
      return 'Please enter your height';
    }

    // Height is always stored in centimeters; validate the canonical bounds
    // (single source of truth: AppDefaults) regardless of display unit so
    // toggling units can't reject a legit value.
    if (height < AppDefaults.minHeightCm || height > AppDefaults.maxHeightCm) {
      return isMetric
          ? 'Please enter a valid height (100-250 cm)'
          : 'Please enter a valid height (3\'3" - 8\'2")';
    }

    return null;
  }

  /// Validates if the weight is valid
  static String? validateWeight(double? weight, {bool isMetric = true}) {
    if (weight == null) {
      return 'Please enter your weight';
    }

    // Weight is always stored in kilograms; validate the canonical bounds
    // (single source of truth: AppDefaults) regardless of display unit so
    // toggling units can't reject a legit value.
    if (weight < AppDefaults.minWeightKg || weight > AppDefaults.maxWeightKg) {
      return isMetric
          ? 'Please enter a valid weight (20-300 kg)'
          : 'Please enter a valid weight (44-661 lbs)';
    }

    return null;
  }

  /// Validates if the climbing grade selection is valid
  static String? validateClimbingGrade(String? scale, String? grade) {
    if (scale == null || grade == null) {
      return null; // Climbing grades are optional
    }

    if (scale.isEmpty || grade.isEmpty) {
      return 'Please select both scale and grade';
    }

    return null;
  }

  /// Validates if the complete onboarding form is valid
  static bool isOnboardingFormValid({
    required String? fullName,
    required String? username,
    required DateTime? birthDate,
    required Gender? gender,
    required double? height,
    required double? weight,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
    bool isMetric = true,
  }) {
    // Required fields validation
    if (validateFullName(fullName) != null) return false;
    if (validateUsername(username) != null) return false;
    if (validateBirthDate(birthDate) != null) return false;
    if (validateGender(gender) != null) return false;
    if (validateHeight(height, isMetric: isMetric) != null) return false;
    if (validateWeight(weight, isMetric: isMetric) != null) return false;

    // Optional climbing grades validation
    if (boulderingScale != null && boulderingGrade != null) {
      if (validateClimbingGrade(boulderingScale, boulderingGrade) != null) {
        return false;
      }
    }

    if (sportClimbingScale != null && sportClimbingGrade != null) {
      if (validateClimbingGrade(sportClimbingScale, sportClimbingGrade) != null) {
        return false;
      }
    }

    return true;
  }
}
