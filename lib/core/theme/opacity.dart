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

  // Hand box (structured training) alphas
  /// Active hand box shadow alpha (0.35)
  static const double handShadow = 0.35;

  /// Inactive hand box fill alpha (0.04)
  static const double handInactiveFill = 0.04;

  /// Inactive hand box border alpha (0.14)
  static const double handInactiveBorder = 0.14;

  /// Inactive hand box content opacity (0.4)
  static const double handInactiveContent = 0.4;

  /// Lit set pip alpha in the active hand box (0.95)
  static const double pipLitActive = 0.95;

  /// Lit set pip alpha in the inactive hand box (0.35)
  static const double pipLitInactive = 0.35;

  /// Unlit set pip alpha in the active hand box (0.28)
  static const double pipDimActive = 0.28;

  /// Unlit set pip alpha in the inactive hand box (0.12)
  static const double pipDimInactive = 0.12;

  // Private constructor to prevent instantiation
  const AppOpacity._();
}