/// Copy for the training pages: the profile list, live sessions and the save
/// pages.
abstract final class TrainingSessionStrings {
  // Structured training session
  static const String exitSession = 'Exit Session';
  static const String connectDevice = 'Connect Device';
  static const String continueLabel = 'Continue';
  static const String deviceDisconnectedTitle = 'Device Disconnected';
  static const String deviceDisconnectedMessage =
      'Your training device is disconnected. Please reconnect to continue your session.';
  static const String sessionTimedOutTitle = 'Session Timed Out';
  static const String sessionTimedOutMessage =
      'Your training session was paused for more than 10 minutes. You can still save your progress.';
  static const String skipRest = 'Skip rest';
  static const String skipRep = 'Skip rep';

  // Playground and max pull session
  static const String initializingTraining = 'Initializing training...';
  static const String startErrorMessage =
      'Check the device is on and in range, then try again.';

  // Save pages
  static const String maxPullSave = 'Max Pull Save';
  static const String trainingSave = 'Training Save';
  static const String profileNotFound = 'Profile not found';
  static String loadError(String error) => 'Error: $error';

  // Training page
  static const String trainingTitle = 'Training';
  static const String noDeviceConnected = 'No device connected';
  static const String startTrainingFailed =
      'Couldn\'t start training. Check the device is on and in range.';
  static const String saveProfileOrderFailed = 'Failed to save profile order';
  static String profileCreated(String name) => 'Profile "$name" created';
  static String profileDeleted(String name) => 'Profile "$name" deleted';

  // Training profile card
  static const String unknownDevice = 'Unknown Device';
  static const String selectDevice = 'Select Device';
  static const String startTraining = 'Start Training';
  static const String deviceMissingWarning =
      'Device missing - Select a device to continue';
  static const String deviceLabel = 'Device';
  static const String targetPowerLabel = 'Target Power';
  static const String setsLabel = 'Sets';
  static const String workRepsLabel = 'Work Reps';
  static const String totalDurationLabel = 'Total Duration';
  static const String setsBreakdown = 'Sets Breakdown';
  static const String targetPercentMaxPull = '% Max Pull';
  static const String targetPercentTodaysMax = '% Today\'s Max';
  static const String targetManual = 'Manual (kg)';
  static String profileSummary({
    required int sets,
    required int reps,
    required String duration,
    required String device,
  }) =>
      '$sets sets • $reps reps • $duration • $device';
  static String moreSets(int count) => '+ $count more sets';
  static String workRepsInSet(int count) => '$count work reps';
}
