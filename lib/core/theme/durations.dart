/// Design system duration constants
/// Provides consistent animation timing throughout the application
class AppDurations {
  /// Fast animation duration (150ms)
  static const Duration fast = Duration(milliseconds: 150);
  
  /// Medium animation duration (300ms)
  static const Duration medium = Duration(milliseconds: 300);
  
  /// Slow animation duration (500ms)
  static const Duration slow = Duration(milliseconds: 500);
  
  /// Timeout duration (30 seconds)
  static const Duration timeout = Duration(seconds: 30);
  
  // Private constructor to prevent instantiation
  const AppDurations._();
}