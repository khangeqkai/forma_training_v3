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

  // Navigation sections
  static const String benchmarks = 'Benchmarks';
  static const String trainings = 'Training';

  // Benchmark types
  static const String acceleration = 'Acceleration';
  static const String powerLock = 'Power Lock';

  // Training types
  static const String power = 'Power';

  // Training descriptions
  static const String playgroundDescription = 'Have a muck around.';
  static const String maxPullDescription = 'Test your peak pull force.';
  static const String protocolsDescription =
      '3 ways to improve finger density.';
  static const String trainingSessionDescription = 'Training session';

  // Section descriptions
  static const String benchmarksDescription = 'Measure your performance.';
  static const String trainingsDescription = 'Build finger strength.';

  // Benchmark descriptions
  static const String accelerationDescription = 'Test explosive power.';
  static const String powerLockDescription = 'Measure grip strength endurance.';

  // Training descriptions
  static const String powerDescription = 'Build explosive strength.';

  // Status messages
  static const String comingSoon = 'Coming Soon';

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
    'acceleration': AppStrings.acceleration,
    'power_lock': AppStrings.powerLock,
    'power': AppStrings.power,
  };

  static const Map<String, String> descriptions = {
    'playground': AppStrings.playgroundDescription,
    'max_pull': AppStrings.maxPullDescription,
    'protocols': AppStrings.protocolsDescription,
    'acceleration': AppStrings.accelerationDescription,
    'power_lock': AppStrings.powerLockDescription,
    'power': AppStrings.powerDescription,
  };

  // Private constructor to prevent instantiation
  const TrainingStrings._();
}

/// Copy for the session overview insights: compared with last time, and
/// where you fade and fail.
class SessionInsightStrings {
  const SessionInsightStrings._();
  // Compared with last time
  static const String onTarget = 'On target';
  static String lastTimePct(String pct) => '$pct last time';
  static String lastRuns(int count, String workout) =>
      'Your last $count $workout sessions on this edge';
  static String firstRun(String workout) =>
      'First time doing $workout on this edge';
  static const String average = 'average';
  static String repsOf(int done, int planned) => '$done of $planned reps';
  static String lastTimeReps(int done, int planned) =>
      'last time $done of $planned';
  static const String noForceReading = 'No force reading';
  static const String noWorkoutId =
      'This session was saved before sessions recorded their workout, so it '
      'can\'t be compared with other runs.';
  static const String noDevice =
      'No edge was picked when this session was saved, so it can\'t be '
      'compared with other runs.';
  static String historyFailed(Object error) =>
      'Couldn\'t load your earlier runs: $error';
  static const String sparklineLabel = 'On-target percentage by session';

  // Where you fade and fail
  static const String fadeTitle = 'Where it got hard';
  static String forceInSet(int last, int first) =>
      'force in set $last vs set $first';
  static const String heldForce = 'You held your force through every set.';
  static const String notEnoughSets =
      'Needs two sets with force readings to show a change between sets.';
  static const String chartCaption =
      'Average force per rep · outlined = failed';
  static const String chartLabel = 'Average force per rep, grouped by set';
  static String setLabel(int set) => 'Set $set';
  static String failedReps(int count) =>
      count == 1 ? 'failed rep' : 'failed reps';
  static String allFailuresInSet(int set) =>
      'All failed reps were in set $set, the last set.';
  static String samePattern(int count, int of) => count == 0
      ? ' Your last $of runs didn\'t fail there.'
      : ' This also happened in $count of your last $of runs.';
  static String restAdvice(String rest, int set) =>
      'Longer rest between sets (now $rest) or a lower load would keep set '
      '$set on target.';
  static String noRestAdvice(int set) =>
      'A lower load would keep set $set on target.';
  static String fadeFailed(Object error) =>
      'Couldn\'t work out where this session got hard: $error';
  static String unreadableRuns(int count) => count == 1
      ? '1 earlier run can\'t be read and is left out'
      : '$count earlier runs can\'t be read and are left out';

  // session-insight-strings-end
}

/// Copy for max pull insights: target freshness on Start, the Home chart's
/// body-weight and notes views, and the hand gap card.
class MaxPullInsightStrings {
  const MaxPullInsightStrings._();

  // Start: how old the max behind % targets is
  static const freshnessTitle = "Today's targets";
  static String freshnessSubtitle(String loadPct, String device) =>
      '$loadPct of your best on $device';
  static const freshnessBestSubtitle = 'Your best on this edge';
  static String freshnessOfBest(String best) => 'of $best';
  static const freshnessBestLabel = 'best';
  static String freshnessDaysSince(String date) =>
      'days since that best ($date)';
  static String freshnessRecentAverage(String average) =>
      'Your last 3 tests average $average.';
  static String freshnessRecentTarget(String loadPct, String target) =>
      ' At that level, $loadPct is $target.';
  static const freshnessTestFirst = 'Test max pull first';
  static String freshnessTrainWithBest(String best) => 'Train with $best best';
  static const freshnessCancel = 'Cancel';
  static const freshnessTestsChart = 'Your recent max pull tests';

  // Home Max Pull chart
  static const valueModeKg = 'kg';
  static const valueModeLbs = 'lbs';
  static const valueModeBodyWeight = '% body wt';
  static const valueModeGroupLabel = 'Show max pull as';
  static String daysWithoutBodyWeight(int count) => count == 1
      ? '1 day without body weight not shown'
      : '$count days without body weight not shown';
  static const noBodyWeight =
      'None of these tests has a body weight. Tests save your weight from '
      'Profile, so add it there first.';
  static const notesTitle = 'Your notes';
  static const notesClose = 'Close';
  static const noteMarkerHint = 'Gold ring: tap to read your note';

  // Hand gap card
  static const handGapTitle = 'Gap between hands';
  static const handGapNeedsTests = 'Test both hands twice to see the gap.';
  static const handGapNoDevice =
      'Pick an edge on the Max Pull chart to see the gap.';
  static const handGapEven = 'hands even';
  static const handGapLeftWeaker = 'left weaker';
  static const handGapRightWeaker = 'right weaker';
  static String handGapLargest(String gap, String date) => '$gap on $date';
  static const handGapLoadFailed = "Couldn't load your max pull tests.";
  static const handGapBarsLabel = 'Gap per test';
  // max-pull-insight-strings-end
}

/// Copy for the Home training load and effort cards, and the Analytics max
/// pull trends header.
class TrendInsightStrings {
  const TrendInsightStrings._();

  // Home: Last 7 days
  static const String loadTitle = 'Last 7 days';
  static const String loadUnit = 'min';
  static const String loadNone = 'No training in the last 7 days';
  static String loadSummary(int sessions) =>
      'min under load · $sessions ${sessions == 1 ? 'session' : 'sessions'}';
  static const String loadWeeksLabel =
      'Minutes under load per week, last 7 weeks';
  static String loadError(Object error) =>
      'Couldn\'t load your training: $error';

  // Home: Effort vs result
  static const String effortTitle = 'Effort vs result';
  static const String effortQuiet =
      'How your sessions felt matches how they went.';
  static String effortFeltEasy(String workout) => '$workout felt easy';
  static String effortFeltHard(String workout) => '$workout felt hard';
  static const String effortReadyForMore =
      '3 sessions in a row rated easy, all on target. Ready for more load?';
  static const String effortBackOff =
      '3 sessions in a row rated hard and short of target. Worth easing the load?';
  static String effortEdit(String workout) => 'Edit $workout';
  static const String effortWorkoutGone = 'This workout no longer exists.';
  static String effortError(Object error) =>
      'Couldn\'t check your sessions: $error';
  static const Map<String, String> ratingLabels = {
    'very_easy': 'Very easy',
    'easy': 'Easy',
    'moderate': 'Moderate',
    'hard': 'Hard',
    'very_hard': 'Very hard',
  };

  // Analytics: max pull trends
  static const String trendsTitle = 'Trends';
  static String trendsSubtitle(String device, int tests) =>
      '$device · $tests ${tests == 1 ? 'test' : 'tests'}';
  static const String trendsPeak = 'Peak force';
  static const String trendsRfd100 = 'RFD at 100 ms';
  static const String trendsRfd200 = 'RFD at 200 ms';
  static const String trendsLeft = 'Left hand';
  static const String trendsRight = 'Right hand';
  static String trendsChange(String change) => '$change since first test';
  static const String trendsNeedTwo = 'Needs 2 tests on this edge';
  static const String trendsWorking = 'Working out trends…';
  static String trendsUnreadable(int count) => count == 1
      ? '1 test couldn\'t be read'
      : '$count tests couldn\'t be read';
  static const String trendsFasterLower =
      'Your peak is lower than at the start, but you reach force faster.';
  static const String trendsSlowerHigher =
      'Your peak is higher than at the start, but you reach force more slowly.';
  static String trendsError(Object error) =>
      'Couldn\'t work out trends: $error';
  static String unreadableSessions(int count) => count == 1
      ? '1 session can\'t be read and is left out'
      : '$count sessions can\'t be read and are left out';

  // trend-insight-strings-end
}
