/// Application default values and validation ranges
/// Centralized configuration for consistent defaults across the app
class AppDefaults {
  // NOTE: There are intentionally NO default weight/height values here.
  // Bodyweight and height are required user data and must never be fabricated
  // (NO-FALLBACK policy) — the onboarding picker forces a deliberate choice.

  // Validation ranges (metric)
  
  /// Minimum weight in kilograms
  static const double minWeightKg = 20.0;
  
  /// Maximum weight in kilograms
  static const double maxWeightKg = 300.0;
  
  /// Minimum height in centimeters
  static const double minHeightCm = 100.0;
  
  /// Maximum height in centimeters
  static const double maxHeightCm = 250.0;
  
  // Validation ranges (imperial equivalents)
  
  /// Minimum weight in pounds (equivalent to minWeightKg)
  static const double minWeightLbs = 44.0;
  
  /// Maximum weight in pounds (equivalent to maxWeightKg)
  static const double maxWeightLbs = 661.0;
  
  /// Minimum height in inches (equivalent to minHeightCm)
  static const double minHeightInches = 39.0;
  
  /// Maximum height in inches (equivalent to maxHeightCm)
  static const double maxHeightInches = 98.0;
  
  // Unit conversion constants
  
  /// Kilograms to pounds conversion multiplier
  static const double kgToLbsMultiplier = 2.20462;
  
  /// Centimeters to feet conversion multiplier
  static const double cmToFtMultiplier = 0.0328084;
  
  /// Centimeters to inches conversion multiplier
  static const double cmToInchMultiplier = 0.393701;
  
  /// Inches per foot
  static const int inchesPerFoot = 12;
  
  // Form defaults
  
  /// Default age for date picker (years ago from current date)
  static const int defaultAgeYears = 25;
  
  /// Minimum age for user registration
  static const int minAgeYears = 13;
  
  /// Maximum age for user registration
  static const int maxAgeYears = 120;
  
  // Precision settings
  
  /// Weight decimal places for display
  static const int weightDecimalPlaces = 1;
  
  /// Height decimal places for display (metric)
  static const int heightDecimalPlaces = 0;
  
  /// Imperial height decimal places
  static const int imperialHeightDecimalPlaces = 0;
  
  // Shared preferences keys
  
  /// Key for storing unit system preference
  static const String unitSystemKey = 'unit_system';
  
  /// Key for storing theme mode preference
  static const String themeModeKey = 'theme_mode';
  
  /// Key for storing color scheme preference
  static const String colorSchemeKey = 'color_scheme';
  
  /// Key for storing onboarding completion status
  static const String onboardingCompleteKey = 'onboarding_complete';
  
  // Private constructor to prevent instantiation
  const AppDefaults._();
}