/// Copy for the training pages: the profile list, live sessions and the save
/// pages.
abstract final class TrainingSessionStrings {
  static const String stepStillSaving =
      'The last rep was still saving when the workout ended. Check it on the review page.';
  static String endFailed(Object error) =>
      "Couldn't end the workout: $error. Tap back to try again.";
  // Structured training session
  static const String continueLabel = 'Continue';
  static String tareFailed(String reason) => "Couldn't zero the reading: $reason";
  static String rowNotSaved(Object? error) =>
      "Couldn't save this part of the workout: $error";
  static const String selectDeviceToSave =
      'Select the device you trained on before saving.';
  static const String sessionTimedOutTitle = 'Session Timed Out';
  static String sessionTimedOutMessage(int minutes) =>
      'Your session was paused for more than $minutes minutes. You can still save your progress.';

  // Device link during a session (TrainingLinkBanner)
  static const String linkNoDataTitle = 'Waiting for data';
  static const String linkNoDataMessage =
      'No reading from your device. Holds don\'t count until it\'s back.';
  static const String linkReconnectingTitle = 'Reconnecting…';
  static const String linkReconnectingMessage =
      'Lost connection to your device. Connecting to it again.';
  static const String linkResumingTitle = 'Resuming…';
  static const String linkResumingMessage = 'Starting your device again.';
  static const String linkLostTitle = 'Lost connection to your device';
  static const String linkLostMessage =
      'Check it\'s on and in range, then reconnect.';
  static const String reconnect = 'Reconnect';
  static const String findDevice = 'Find device';
  static const String repRestartsWhenBack =
      'Your rep will restart once it\'s back.';
  static const String restContinuesUntilBack =
      'Your rest continues. Reconnect before it ends.';
  static const String maxPullPausedUntilBack =
      'Your session is paused until it\'s back.';
  static const String playgroundRestartsWhenBack =
      'Playground starts again once it\'s back.';
  static const String screenMayLockTitle = 'Your screen may lock';
  static const String screenMayLockMessage =
      'The screen can\'t be kept on here. Turn off auto-lock while training, or your session pauses when the screen locks.';
  static const String gotIt = 'Got it';
  static const String skipRest = 'Skip rest';
  static const String skipRep = 'Skip rep';

  // Playground and max pull session
  static const String initializingTraining = 'Initializing training...';
  static const String startErrorMessage =
      'Check the device is on and in range, then try again.';

  // Save pages
  static const String maxPullSave = 'Save max pull';
  static const String trainingSave = 'Save workout';
  static const String profileNotFound = 'Profile not found';
  static String loadError(String error) => 'Error: $error';

  // Training page
  static const String newWorkout = 'New workout';
  static const String noDeviceConnected = 'No device connected';
  static const String startTrainingFailed =
      'Couldn\'t start training. Check the device is on and in range.';
  static const String deviceLostBeforeStart =
      'The device disconnected before the workout started. Start it again once the device is back.';
  static const String saveProfileOrderFailed = 'Failed to save profile order';
  static String profileCreated(String name) => 'Profile "$name" created';
  static String profileDeleted(String name) => 'Profile "$name" deleted';

  // Training profile card
  static const String unknownDevice = 'Unknown Device';
  static const String selectDevice = 'Select Device';
  static const String startTraining = 'Start Training';
  static const String startingTraining = 'Starting…';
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
