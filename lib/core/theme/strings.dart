/// Design system string constants
/// Provides consistent string values throughout the application
/// These should eventually be replaced with proper localization
class AppStrings {
  // Training related strings
  static const String timeToTrain = 'Time to train.';
  static const String playground = 'Playground';
  static const String maxPull = 'Max Pull';
  static const String sustainableForce = 'Sustainable Force';
  static const String protocols = 'Protocols';
  static const String training = 'Training';
  
  // Navigation sections
  static const String benchmarks = 'Benchmarks';
  static const String trainings = 'Training';
  
  // Benchmark types
  static const String acceleration = 'Acceleration';
  static const String powerLock = 'Power Lock';
  
  // Training types
  static const String power = 'Power';
  static const String endurance = 'Endurance';
  
  // Training descriptions
  static const String playgroundDescription = 'Have a muck around.';
  static const String maxPullDescription = 'Test your peak pull force.';
  static const String sustainableForceDescription = 'Test sustained grip strength over time.';
  static const String protocolsDescription = '3 ways to improve finger density.';
  static const String trainingSessionDescription = 'Training session';
  
  // Section descriptions
  static const String benchmarksDescription = 'Measure your performance.';
  static const String trainingsDescription = 'Build finger strength.';
  
  // Benchmark descriptions
  static const String accelerationDescription = 'Test explosive power.';
  static const String powerLockDescription = 'Measure grip endurance.';
  
  // Training descriptions
  static const String powerDescription = 'Build explosive strength.';
  static const String enduranceDescription = 'Improve sustained power.';
  
  // Status messages
  static const String comingSoon = 'Coming Soon';
  
  // Training page overlay text
  static const String playgroundOverlay = 'Playground';
  static const String sustainableForceOverlay = 'Sustainable Force';
  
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
    'acceleration': AppStrings.acceleration,
    'power_lock': AppStrings.powerLock,
    'power': AppStrings.power,
    'endurance': AppStrings.endurance,
  };
  
  static const Map<String, String> descriptions = {
    'playground': AppStrings.playgroundDescription,
    'max_pull': AppStrings.maxPullDescription,
    'protocols': AppStrings.protocolsDescription,
    'acceleration': AppStrings.accelerationDescription,
    'power_lock': AppStrings.powerLockDescription,
    'power': AppStrings.powerDescription,
    'endurance': AppStrings.enduranceDescription,
  };
  
  // Private constructor to prevent instantiation
  const TrainingStrings._();
}