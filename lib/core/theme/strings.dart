/// Design system string constants
/// Provides consistent string values throughout the application
/// These should eventually be replaced with proper localization
class AppStrings {
  // Training related strings
  static const String timeToTrain = 'Time to train.';
  static const String playground = 'Playground';
  static const String maxPull = 'Max Pull';
  static const String protocols = 'Protocols';
  static const String training = 'Training';
  
  // Training descriptions
  static const String playgroundDescription = 'Have a muck around.';
  static const String maxPullDescription = 'Test your peak pull force.';
  static const String protocolsDescription = '3 ways to improve finger density.';
  static const String trainingSessionDescription = 'Training session';
  
  // Status messages
  static const String comingSoon = 'Training interface coming soon';
  
  // Training page overlay text
  static const String playgroundOverlay = 'Playground';
  
  // Device pairing
  static const String pairDevice = 'Pair Device';
  static const String connected = 'Connected';
  
  // Private constructor to prevent instantiation
  const AppStrings._();
}

/// Training type mappings for consistent string handling
class TrainingStrings {
  static const Map<String, String> titles = {
    'playground': AppStrings.playground,
    'max_pull': AppStrings.maxPull,
    'protocols': AppStrings.protocols,
  };
  
  static const Map<String, String> descriptions = {
    'playground': AppStrings.playgroundDescription,
    'max_pull': AppStrings.maxPullDescription,
    'protocols': AppStrings.protocolsDescription,
  };
  
  // Private constructor to prevent instantiation
  const TrainingStrings._();
}