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
  static const String addSet = 'Add set';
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
  static const String chooseTemplate =
      'Choose a template workout';
  static const String complete = 'Complete';
  static const String done = 'Done';
  static const String copy = 'Copy';
  static const String copyProfile = 'Copy workout';
  static const String couldntStart = 'Couldn\'t start';
  static const String create = 'Create';
  static const String currentSelection = 'Current Selection';
  static const String delete = 'Delete';
  static const String deleteProfile = 'Delete workout';
  static String deleteRepetitions(Object v1) => 'Delete $v1 Repetitions?';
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

  // Max pull and Playground hand boxes
  /// Under a hand's best pull: "kg max".
  static String handBestCaption(String unit) => '$unit max';

  /// Save page hand boxes: the caption under each hand's max, the tag on a
  /// record and the line shown when the record can't be read.
  static const String saveHandMaxCaption = 'max';
  static const String newBest = 'New best';
  static const String recordCheckFailed =
      "Couldn't check your record on this edge.";

  /// A hand that has not pulled yet this session.
  static const String noPullYet = '–';
  static String handBest(String hand, String value, String unit) =>
      '$hand, best $value $unit';
  static String handNoPullYet(String hand) => '$hand, no pull yet';
  static const String letGoToSwitchHand = 'Let go to switch hands';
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

  /// The last seconds of a rest: the number alone.
  static String restFinalCount(int seconds) => '$seconds';
  /// The target on a workout's band: one decimal, none when it is whole
  /// (32 kg, 28.8 kg).
  static String bandTarget(double value, String unit) {
    final text = value.toStringAsFixed(1);
    final trimmed =
        text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
    return '$trimmed $unit';
  }
  static const String rest = 'Rest';
  static const String resumingTraining = 'Resuming Training';
  static const String retry = 'Retry';
  static const String selectADevice = 'Select a device';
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
  /// The editor's one total line: "3 sets · 15 reps · ~20m 30s".
  static String workoutSummary(int sets, int reps, String duration) =>
      '$sets sets · $reps reps · $duration';
  static const String newWorkoutName = 'New workout';
  static const String noWorkoutsYet = 'No workouts yet';
  static const String startFromTemplate =
      'Start from a template. You can change it after.';
  static const String buildYourOwn = 'Build your own';
  static String templateSummary(int sets, int reps, String duration) =>
      '$sets sets · $reps reps · $duration';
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

  // Rep sheet: several reps at once
  static const String repsPerHand = 'Reps per hand';
  static const String repOrder = 'Order';
  static const String orderAlternate = 'Switch each rep';

  /// "Left, then right".
  static String orderOneThenOther(String first, String other) =>
      '$first, then ${other.toLowerCase()}';

  /// "Left only".
  static String orderSameHand(String hand) => '$hand only';
  static const String restBetween = 'Rest between';
  static const String fewer = 'Fewer';
  static const String more = 'More';
  static const String shorterRest = 'Shorter rest';
  static const String longerRest = 'Longer rest';
  static const String targetLeftKgWheel = 'Left, kg';
  static const String targetRightKgWheel = 'Right, kg';
  static const String addRest = 'Add rest';

  /// "1:30" from 90 s; "25 s" under a minute.
  static String duration(int seconds) => seconds < 60
      ? '$seconds s'
      : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  /// "Add 6 reps + 5 rests"; rests left out when there are none.
  static String addReps(int reps, int rests) => rests == 0
      ? 'Add $reps reps'
      : 'Add $reps reps + $rests rests';
  static const String restNone = 'None';

  /// A rest between reps of a set: "1:00 rest".
  static String restInSet(int seconds) => '${duration(seconds)} rest';

  /// What a run of reps adds, in numbers: "3 left".
  static String runOneHand(int reps, String hand) =>
      '$reps ${hand.toLowerCase()}';

  /// "Left and right, 3 times"; "Left and right" for one each.
  static String runAlternate(int perHand) =>
      perHand == 1 ? 'Left and right' : 'Left and right, $perHand times';

  /// "3 left, then 3 right".
  static String runOneThenOther(int perHand, String first, String other) =>
      '$perHand ${first.toLowerCase()}, then $perHand ${other.toLowerCase()}';

  /// "3 left, then 3 right · 25 s rest between"; no rest part without rests.
  static String runSummary(String reps, int restSeconds) => restSeconds > 0
      ? '$reps · ${duration(restSeconds)} rest between'
      : reps;

  // Select mode and editing several reps
  static const String select = 'Select';
  static const String edit = 'Edit';
  static String selectedCount(int n) => '$n selected';
  static String pickAll(int n) => 'All ($n)';
  static String pickReps(int n) => 'Reps ($n)';
  static String pickRests(int seconds, int n) => 'Rests ${duration(seconds)} ($n)';
  static const String copySet = 'Copy set';
  static const String setMenu = 'Set actions';
  static const String template = 'Template';
  /// A set's header: "6 reps · 4m 47s".
  static String setSummary(int reps, String duration) => '$reps reps · $duration';
  static const String deleteSet = 'Delete set';
  static String repsAndRests(int reps, int rests) => [
        if (reps > 0) reps == 1 ? '1 rep' : '$reps reps',
        if (rests > 0) rests == 1 ? '1 rest' : '$rests rests',
      ].join(' and ');
  static String editSelection(String what) => 'Edit $what';
  static String changeSelection(String what) => 'Change $what';
  static const String mixed = 'Mixed';
  static const String mixedHint =
      'Mixed: the selected values differ. They stay as they are unless you move that wheel.';
  static const String moveAWheel = 'Move a wheel to change';
  static const String chooseTarget = 'Move the target wheel to set one';
  static String changed(String what) => 'Changed $what';
  static const String undo = 'Undo';
  static const String cantUndo =
      "Can't undo: the workout has changed since.";

  // Max pull finish, zero dialog, Train tab chips.
  static const String finish = 'Finish';
  static const String maxPullChip = 'Max pull';
  static const String zeroTitle = 'Zero the reading';
  static const String zeroDontPull = "Don't pull yet.";
  static const String zeroing = 'Zeroing…';
  static const String startWorkout = 'Start workout';
  static const String startShort = 'Start';
  static String startWorkoutNamed(String name) => 'Start $name';
}
