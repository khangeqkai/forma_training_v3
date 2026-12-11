/// Design system component height constants
/// Provides consistent component sizing throughout the application
class AppComponentHeights {
  /// Small button height (40.0)
  static const double buttonSmall = 40.0;
  
  /// Medium button height (48.0)
  static const double buttonMedium = 48.0;
  
  /// Large button height (56.0)
  static const double buttonLarge = 56.0;
  
  /// Input field height (56.0)
  static const double inputField = 56.0;
  
  /// Large input field height (72.0)
  static const double inputFieldLarge = 72.0;
  
  /// Training card height - small mobile (112.0)
  static const double trainingCardSmall = 112.0;
  
  /// Training card height - standard (120.0)
  static const double trainingCardStandard = 120.0;
  
  /// Dialog minimum height (200.0)
  static const double dialogMinimum = 200.0;
  
  /// Divider height (1.0)
  static const double divider = 1.0;
  
  // Private constructor to prevent instantiation
  const AppComponentHeights._();
}
/// Fixed sizes of particular components.
abstract final class AppComponentSizes {
  /// Profile picture diameter (88)
  static const double profileImage = 88.0;

  /// L/R hand containers in max pull and structured training (176)
  static const double handContainer = 176.0;

  /// The shortest the hand containers get on a short screen before the
  /// live readout moves down instead (112)
  static const double handContainerMin = 112.0;
}
