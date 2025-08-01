/// Design system opacity constants
/// Provides consistent opacity values throughout the application
class AppOpacity {
  /// Disabled state opacity (0.5) - for inactive elements
  static const double disabled = 0.5;
  
  /// Muted text opacity (0.6) - for subtle text elements
  static const double muted = 0.6;
  
  /// Secondary text opacity (0.8) - for secondary content
  static const double secondary = 0.8;
  
  // Hand selection gradient alpha values
  /// Transparent alpha (0.0) - for gradient start
  static const double transparent = 0.0;
  
  /// Light alpha (0.15) - for gradient middle
  static const double light = 0.15;
  
  /// Medium alpha (0.33) - for gradient end
  static const double medium = 0.33;

  // Private constructor to prevent instantiation
  const AppOpacity._();
}