/// Design system duration constants
/// Provides consistent animation timing throughout the application
class AppDurations {
  /// Extra fast animation duration (100ms)
  static const Duration extraFast = Duration(milliseconds: 100);
  
  /// Fast animation duration (150ms)
  static const Duration fast = Duration(milliseconds: 150);
  
  /// Medium animation duration (300ms)
  static const Duration medium = Duration(milliseconds: 300);
  
  /// Slow animation duration (500ms)
  static const Duration slow = Duration(milliseconds: 500);
  
  /// Extra slow animation duration (800ms)
  static const Duration extraSlow = Duration(milliseconds: 800);
  
  /// Notification display duration (4 seconds)
  static const Duration notification = Duration(seconds: 4);
  
  /// Snack bar display duration (3 seconds)
  static const Duration snackBar = Duration(seconds: 3);
  
  /// Short delay duration (1 second)
  static const Duration shortDelay = Duration(seconds: 1);
  
  /// Long delay duration (2 seconds)
  static const Duration longDelay = Duration(seconds: 2);
  
  /// Timeout duration (30 seconds)
  static const Duration timeout = Duration(seconds: 30);
  
  // Private constructor to prevent instantiation
  const AppDurations._();
}