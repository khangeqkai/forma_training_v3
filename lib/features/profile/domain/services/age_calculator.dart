/// Service for calculating age from date of birth
/// Contains business logic for age-related calculations and validations
class AgeCalculator {
  /// Calculate age in years from birth date
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    // Check if birthday hasn't occurred this year
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }
  
  /// Check if age is within valid range for registration
  static bool isValidAge(DateTime birthDate) {
    final age = calculateAge(birthDate);
    return age >= 13 && age <= 120;
  }
  
  /// Get age validation error message
  static String? getAgeValidationError(DateTime birthDate) {
    final age = calculateAge(birthDate);
    
    if (age < 13) {
      return 'You must be at least 13 years old';
    }
    
    if (age > 120) {
      return 'Please enter a valid date of birth';
    }
    
    return null;
  }
  
  /// Calculate age from birth date and current date
  static int calculateAgeFromDates(DateTime birthDate, DateTime currentDate) {
    int age = currentDate.year - birthDate.year;
    
    if (currentDate.month < birthDate.month || 
        (currentDate.month == birthDate.month && currentDate.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }
  
  // Private constructor to prevent instantiation
  const AgeCalculator._();
}