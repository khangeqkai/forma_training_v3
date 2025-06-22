import 'dart:core';

/// Centralized form validation service with comprehensive validation rules
class FormValidators {
  /// Minimum age requirement (13 years)
  static const int minAge = 13;
  
  /// Maximum age requirement (120 years)
  static const int maxAge = 120;
  
  /// Minimum weight in kg
  static const double minWeightKg = 20.0;
  
  /// Maximum weight in kg  
  static const double maxWeightKg = 300.0;
  
  /// Minimum height in cm
  static const double minHeightCm = 100.0;
  
  /// Maximum height in cm
  static const double maxHeightCm = 250.0;
  
  /// Email validation with comprehensive checks
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    
    final trimmedValue = value.trim();
    
    // Check minimum length
    if (trimmedValue.length < 5) {
      return 'Please enter a valid email address';
    }
    
    // Check maximum length (RFC 5321 limit)
    if (trimmedValue.length > 254) {
      return 'Email address is too long';
    }
    
    // Comprehensive email regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    
    if (!emailRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid email address';
    }
    
    // Additional validation checks
    if (trimmedValue.startsWith('.') || trimmedValue.endsWith('.')) {
      return 'Please enter a valid email address';
    }
    
    if (trimmedValue.contains('..')) {
      return 'Please enter a valid email address';
    }
    
    // Check for valid domain structure
    final parts = trimmedValue.split('@');
    if (parts.length != 2) {
      return 'Please enter a valid email address';
    }
    
    final domain = parts[1];
    if (domain.startsWith('.') || domain.endsWith('.') || domain.startsWith('-') || domain.endsWith('-')) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }
  
  /// Name validation
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    
    final trimmedValue = value.trim();
    
    if (trimmedValue.length < 2) {
      return 'Name must be at least 2 characters long';
    }
    
    if (trimmedValue.length > 50) {
      return 'Name must be less than 50 characters';
    }
    
    // Allow letters, spaces, hyphens, and apostrophes
    final nameRegex = RegExp(r"^[a-zA-Z\s\-']+$");
    if (!nameRegex.hasMatch(trimmedValue)) {
      return 'Name can only contain letters, spaces, hyphens, and apostrophes';
    }
    
    // Ensure it doesn't start or end with space, hyphen, or apostrophe
    if (trimmedValue.startsWith(' ') || trimmedValue.startsWith('-') || trimmedValue.startsWith("'") ||
        trimmedValue.endsWith(' ') || trimmedValue.endsWith('-') || trimmedValue.endsWith("'")) {
      return 'Name cannot start or end with space, hyphen, or apostrophe';
    }
    
    return null;
  }
  
  /// Phone number validation (flexible format)
  static String? validatePhoneNumber(String? value, {bool isRequired = false}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Phone number is required' : null;
    }
    
    final trimmedValue = value.trim();
    
    // Remove common formatting characters for validation
    final digitsOnly = trimmedValue.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Please enter a valid phone number';
    }
    
    // Basic phone format validation (allows various international formats)
    final phoneRegex = RegExp(r'^[\+]?[\d\s\-\(\)\.]{10,20}$');
    if (!phoneRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid phone number';
    }
    
    return null;
  }
  
  /// Weight validation (in kg)
  static String? validateWeight(String? value, {bool isRequired = true}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Weight is required' : null;
    }
    
    final double? weight = double.tryParse(value.trim());
    if (weight == null) {
      return 'Please enter a valid weight';
    }
    
    if (weight < minWeightKg || weight > maxWeightKg) {
      return 'Weight must be between ${minWeightKg.toInt()} and ${maxWeightKg.toInt()} kg';
    }
    
    return null;
  }
  
  /// Height validation (in cm)
  static String? validateHeight(String? value, {bool isRequired = true}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Height is required' : null;
    }
    
    final double? height = double.tryParse(value.trim());
    if (height == null) {
      return 'Please enter a valid height';
    }
    
    if (height < minHeightCm || height > maxHeightCm) {
      return 'Height must be between ${minHeightCm.toInt()} and ${maxHeightCm.toInt()} cm';
    }
    
    return null;
  }
  
  /// Age validation
  static String? validateAge(int? age) {
    if (age == null) {
      return 'Age is required';
    }
    
    if (age < minAge || age > maxAge) {
      return 'Age must be between $minAge and $maxAge years';
    }
    
    return null;
  }
  
  /// Date of birth validation
  static String? validateDateOfBirth(DateTime? dateOfBirth) {
    if (dateOfBirth == null) {
      return 'Date of birth is required';
    }
    
    final now = DateTime.now();
    final age = now.year - dateOfBirth.year - 
        (now.month < dateOfBirth.month || 
         (now.month == dateOfBirth.month && now.day < dateOfBirth.day) ? 1 : 0);
    
    if (dateOfBirth.isAfter(now)) {
      return 'Date of birth cannot be in the future';
    }
    
    if (age < minAge) {
      return 'You must be at least $minAge years old';
    }
    
    if (age > maxAge) {
      return 'Please enter a valid date of birth';
    }
    
    return null;
  }
  
  /// OTP validation
  static String? validateOtp(String? value, {int expectedLength = 6}) {
    if (value == null || value.trim().isEmpty) {
      return 'Verification code is required';
    }
    
    final trimmedValue = value.trim();
    
    if (trimmedValue.length != expectedLength) {
      return 'Verification code must be $expectedLength digits';
    }
    
    // Ensure it's all digits
    if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
      return 'Verification code must contain only numbers';
    }
    
    return null;
  }
  
  /// Password validation (if needed in future)
  static String? validatePassword(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters long';
    }
    
    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    
    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    
    // Check for at least one digit
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    
    // Check for at least one special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    
    return null;
  }
  
  /// Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  
  /// Text length validation
  static String? validateLength(
    String? value, 
    String fieldName, {
    int? minLength,
    int? maxLength,
    bool isRequired = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? '$fieldName is required' : null;
    }
    
    final trimmedValue = value.trim();
    
    if (minLength != null && trimmedValue.length < minLength) {
      return '$fieldName must be at least $minLength characters long';
    }
    
    if (maxLength != null && trimmedValue.length > maxLength) {
      return '$fieldName must be less than $maxLength characters';
    }
    
    return null;
  }
  
  /// Number range validation
  static String? validateNumberRange(
    String? value,
    String fieldName, {
    double? min,
    double? max,
    bool isRequired = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? '$fieldName is required' : null;
    }
    
    final double? number = double.tryParse(value.trim());
    if (number == null) {
      return 'Please enter a valid number for $fieldName';
    }
    
    if (min != null && number < min) {
      return '$fieldName must be at least $min';
    }
    
    if (max != null && number > max) {
      return '$fieldName must be at most $max';
    }
    
    return null;
  }
  
  /// URL validation
  static String? validateUrl(String? value, {bool isRequired = false}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'URL is required' : null;
    }
    
    final trimmedValue = value.trim();
    
    try {
      final uri = Uri.parse(trimmedValue);
      if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return 'Please enter a valid URL starting with http:// or https://';
      }
      if (!uri.hasAuthority) {
        return 'Please enter a valid URL';
      }
    } catch (e) {
      return 'Please enter a valid URL';
    }
    
    return null;
  }
  
  /// Gender validation
  static String? validateGender(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Gender is required';
    }
    
    const validGenders = {'male', 'female', 'other', 'prefer_not_to_say'};
    if (!validGenders.contains(value.toLowerCase())) {
      return 'Please select a valid gender option';
    }
    
    return null;
  }
  
  /// Clean and sanitize input
  static String sanitizeInput(String input) {
    return input.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
  
  /// Remove special characters for certain inputs
  static String removeSpecialCharacters(String input) {
    return input.replaceAll(RegExp(r'[^\w\s]'), '');
  }
  
  /// Extract digits only from string (useful for phone numbers)
  static String extractDigits(String input) {
    return input.replaceAll(RegExp(r'[^\d]'), '');
  }
  
  /// Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    final digits = extractDigits(phoneNumber);
    if (digits.length == 10) {
      return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
    }
    return phoneNumber;
  }
  
  /// Combine multiple validators
  static String? combineValidators(String? value, List<String? Function(String?)> validators) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  }
}