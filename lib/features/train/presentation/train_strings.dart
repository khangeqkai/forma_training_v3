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
  static const String addRepetition = 'Add rep';
  static const String addSet = 'Add Set';
  static String deleteProfileMessage(Object v1) =>
      'Are you sure you want to delete "$v1"? This action cannot be undone.';
  static const String deleteRepetitionsMessage =
      'Are you sure you want to delete the selected repetitions? This action cannot be undone.';
  static const String endMaxPullTitle = 'End max pull?';
  static const String endMaxPullMessage =
      'Ending now opens the save screen with your best pull on each hand.';
  static const String endAndSave = 'End and save';
  static const String back = 'Back';
  static const String cancel = 'Cancel';
  static const String cancelTraining = 'Cancel Training';
  static const String chooseTemplate =
      'Choose a template workout';
  static const String complete = 'Complete';
  static const String done = 'Done';
  static const String continueLabel = 'Continue';
  static const String copy = 'Copy';
  static const String copyProfile = 'Copy workout';
  static const String couldntStart = 'Couldn\'t start';
  static const String create = 'Create';
  static const String tareInstructions =
      'Current force reading from your device. Tap "Tare" to zero the current reading, then "Continue" to start training.';
  static const String currentReading = 'Current Reading';
  static const String currentSelection = 'Current Selection';
  static const String delete = 'Delete';
  static const String deleteProfile = 'Delete workout';
  static String deleteRepetitions(Object v1) => 'Delete $v1 Repetitions?';
  static const String deselectAll = 'Deselect All';
  static const String deviceDisconnected = 'Device Disconnected';
  static const String discard = 'Discard';
  static const String discardChanges = 'Discard Changes?';
  static const String down = 'DOWN';
  static const String endAndReview = 'End and review';
  static const String copyProfilePrompt =
      'Name the copy.';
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
  static const String noDevicesAvailable = 'No devices available';
  static const String noTrainingDevicesFound = 'No training devices found';
  static const String noTrainingProgramsYet = 'No workouts yet';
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
  static const String trainingConfiguration = 'New workout';
  static const String trainingDevice = 'Device';
  static const String trainingTemplates = 'Training Templates';
  static const String tryAgain = 'Try again';
  static String waitingForConnection(Object v1) => 'Waiting for connection$v1';
  static const String weightKg = 'Weight (kg)';
  static const String work = 'Work';
  static const String unsavedChangesMessage =
      'You have unsaved changes. Are you sure you want to discard them?';
  static String reconnectDevice(Object v1) => 'Reconnect $v1 to continue';
  static const String reconnectYourDevice = 'Reconnect your device to continue';
  static const String discardMaxPullTitle = 'Discard this test?';
  static const String discardMaxPullNothing = "This test won't be saved.";
  /// [peaks]: "Left 34.1 kg and right 36.0 kg".
  static String discardMaxPullPeaks(String peaks) => "$peaks won't be saved.";
  static String handPeak(String hand, String value) => '$hand $value';
  static const String leftHand = 'Left';
  static const String rightHand = 'Right';
  static const String rightHandLower = 'right';
  static String bothPeaks(String left, String right) => '$left and $right';
  /// "3 sets • 18 reps • 17 rests"; rests left out when there are none.
  static String setsRepsRests(int sets, int reps, int rests) =>
      rests == 0
          ? '$sets sets • $reps reps'
          : '$sets sets • $reps reps • $rests rests';
  static const String newWorkoutName = 'New workout';
  static const String noWorkoutsYet = 'No workouts yet';
  static const String startFromTemplate =
      'Start from a template. You can change it after.';
  static const String buildYourOwn = 'Build your own';
  static String templateSummary(int sets, int reps, String duration) =>
      '$sets sets • $reps reps • $duration';
  static const String tapToZero = 'Tap the number to zero it';
  static const String addRep = 'Add rep';
  static const String saveRep = 'Save rep';
  static const String editLeftRep = 'Edit left hand rep';
  static const String editRightRep = 'Edit right hand rep';
  static const String editRest = 'Edit rest';
  static const String leftHandLabel = 'Left';
  static const String rightHandLabel = 'Right';
  static const String restLabel = 'Rest';
  static const String holdWheel = 'Hold';
  static const String restWheel = 'Rest';
  static const String targetPercentWheel = 'Target, % max pull';
  static const String targetKgWheel = 'Target, kg';
  static String seconds(int s) => '$s s';
  static String percent(int p) => '$p%';
  static String kilograms(int kg) => '$kg kg';
  static const String workoutName = 'Workout name';
  static const String workoutNameHint = 'Name this workout';
  static const String deviceLabel = 'Device';
  static const String targetLabel = 'Target';
  static const String repsLabel = 'Reps';
  static const String workoutNameEmpty = 'Give the workout a name';
  static const String workoutNameTaken =
      'You already have a workout with this name. Choose another.';
  static String workoutUpdated(String name) => '"$name" updated';
  static String workoutSaved(String name) => '"$name" saved';
  static const String saveWorkout = 'Save workout';
  static const String editWorkout = 'Edit workout';
  static const String leftHandFull = 'Left hand';
  static const String rightHandFull = 'Right hand';
  static const String addAtLeastOneRep = 'Add at least one left or right hand rep';
}
