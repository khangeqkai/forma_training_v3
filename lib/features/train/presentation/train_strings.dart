/// User-facing copy of the train feature.
abstract final class TrainStrings {
  static const String clearTargetsTitle = 'Change target type?';
  static String clearTargetsMessage({required bool toPercent}) => toPercent
      ? 'Your targets are in kg. As a % of max pull they would mean '
          'something else, so they will be cleared for you to set again.'
      : 'Your targets are a % of max pull. In kg they would mean '
          'something else, so they will be cleared for you to set again.';
  static const String clearTargets = 'Clear targets';
  static const String setEveryTarget =
      'Set a target for every repetition';
  static const String addTrainingDeviceFirst =
      'Add a training device first to enable device-specific targets';
  static const String addRepetition = 'Add Repetition';
  static const String addSet = 'Add Set';
  static String deleteProfileMessage(Object v1) =>
      'Are you sure you want to delete "$v1"? This action cannot be undone.';
  static const String deleteRepetitionsMessage =
      'Are you sure you want to delete the selected repetitions? This action cannot be undone.';
  static const String endMaxPullMessage =
      'Are you sure you want to end your max pull session?';
  static const String back = 'Back';
  static const String cancel = 'Cancel';
  static const String cancelTraining = 'Cancel Training';
  static const String chooseTemplate =
      'Choose a pre-configured training program';
  static const String complete = 'Complete';
  static const String continueLowercase = 'continue';
  static const String continueLabel = 'Continue';
  static const String copy = 'Copy';
  static const String copyProfile = 'Copy Profile';
  static const String couldntStart = 'Couldn\'t start';
  static const String create = 'Create';
  static const String tareInstructions =
      'Current force reading from your device. Tap "Tare" to zero the current reading, then "Continue" to start training.';
  static const String currentReading = 'Current Reading';
  static const String currentSelection = 'Current Selection';
  static const String delete = 'Delete';
  static const String deleteProfile = 'Delete Profile';
  static String deleteRepetitions(Object v1) => 'Delete $v1 Repetitions?';
  static const String deselectAll = 'Deselect All';
  static const String deviceDisconnected = 'Device Disconnected';
  static const String discard = 'Discard';
  static const String discardChanges = 'Discard Changes?';
  static const String down = 'DOWN';
  static const String end = 'End';
  static const String endAndReview = 'End and review';
  static const String endSession = 'End Session';
  static const String copyProfilePrompt =
      'Enter a name for the copied profile.';
  static const String failedToLoadDevices = 'Failed to load devices';
  static const String getReady = 'Get ready...';
  static String holdCount(Object v1) => 'HOLD $v1';

  /// Under the target zone during a hold (timer paused).
  static const String pullHarder = 'HARDER';

  /// Over the target zone during a hold (timer keeps running).
  static const String easeOff = 'EASE OFF';
  static const String howManyCopies = 'How many copies?';
  static const String intervalTiming = 'Interval Timing';
  static const String keepGoing = 'Keep going';
  static const String unitKg = 'kg';
  static const String unitLbs = 'lbs';
  static String maxValue(Object v1, Object v2) => 'max: $v1 $v2';
  static const String maxPullRequired = 'Max Pull Required';
  static const String measureNow = 'Measure Now';
  static const String no = 'No';
  static const String noDevicesAvailable = 'No devices available';
  static const String noTrainingDevicesFound = 'No training devices found';
  static const String noTrainingProgramsYet = 'No training programs yet';
  static String unreadableWorkouts(int n) => n == 1
      ? '1 workout could not be read and is not shown.'
      : '$n workouts could not be read and are not shown.';
  static String ofTotal(Object v1) => 'of $v1';
  static const String percentage = 'Percentage';
  static const String powerTarget = 'Power Target';
  static const String powerTargetManagement = 'Power Target Management';
  static const String pull = 'PULL';
  static const String rateYourSession = 'Rate your session';
  static const String removeIcon = 'Remove Icon';
  static const String reps = 'Reps';
  static const String repsManagement = 'Reps Management';
  static String restCountdown(Object v1) => 'Rest $v1';
  static const String rest = 'Rest';
  static const String resumingTraining = 'Resuming Training';
  static const String retry = 'Retry';
  static const String selectADevice = 'Select a device';
  static const String selectAll = 'Select All';
  static const String selectDevice = 'Select device';
  static const String selectRepetitionType = 'Select the type of repetition';
  static const String selectYourDevice = 'Select your device';
  static String setNumber(Object v1) => 'Set $v1';
  static const String setLabel = 'Set';
  static String setProgress(Object v1, Object v2) => 'Set $v1/$v2';
  static const String setManagement = 'Set Management';
  static const String setsHoldDuration = 'Sets & Hold Duration';
  static const String setsReps = 'Sets & Reps';
  static const String startTrainingForLiveData =
      'Start training to see live data';
  static const String tareCalibration = 'Tare Calibration';
  static const String targetHands = 'Target Hands';
  static const String trainingConfiguration = 'Training Configuration';
  static const String trainingDevice = 'Training Device';
  static const String trainingTemplates = 'Training Templates';
  static const String tryAgain = 'Try again';
  static String waitingForConnection(Object v1) => 'Waiting for connection$v1';
  static const String weightKg = 'Weight (kg)';
  static const String work = 'Work';
  static const String unsavedChangesMessage =
      'You have unsaved changes. Are you sure you want to discard them?';
  static String reconnectDevice(Object v1) => 'Reconnect $v1 to continue';
  static const String reconnectYourDevice = 'Reconnect your device to continue';
}
