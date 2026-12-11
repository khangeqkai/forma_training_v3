/// Copy for the "Your numbers" page and the Home "All time" card.
class StatsStrings {
  const StatsStrings._();

  static const String pageTitle = 'Your numbers';

  // All time
  static const String allTimeTitle = 'All time';
  static String allTimeSummary(int workouts) =>
      'under load · $workouts ${workouts == 1 ? 'workout' : 'workouts'}';
  static const String repsUnit = 'reps';
  static String carLine(String duration) =>
      'That\'s like holding a small car (1 tonne) off the ground for '
      '$duration.';
  static String allTimeHandsLabel(int left, int right) =>
      'Reps: left hand $left, right hand $right';

  // Records
  static const String recordsTitle = 'Records';
  static const String highestForce = 'Highest force';
  static const String longestOnTarget = 'Longest on target';
  static const String mostRepeated = 'Most repeated';
  static const String cleanSessions = 'Clean sessions';
  static const String leftHand = 'Left hand';
  static const String rightHand = 'Right hand';
  static String repeatedDetail(String name, String firstRun) =>
      '$name · since $firstRun';
  static String cleanDetail(int bestRun) =>
      'Every rep done · best run $bestRun in a row';

  // Time of day
  static const String timeOfDayTitle = 'Time of day';
  static const String morning = 'Morning';
  static const String midday = 'Midday';
  static const String afternoon = 'Afternoon';
  static const String evening = 'Evening';
  static const String night = 'Night';
  static String aboveUsual(String percent) =>
      'Your max pulls average $percent above your usual on the same edge';
  static const String atUsual =
      'Your max pulls here match your usual on the same edge';
  static String slotBarsLabel(String slots) =>
      'Max pulls against your usual: $slots';

  // Day of the week
  static const String weekdayTitle = 'Day of the week';
  static const List<String> weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> weekdayLetters = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S'
  ];
  static String weekdayDetail(String percent, String mostTrained) =>
      '$percent above usual · you train most on $mostTrained';

  // Rest days and streak
  static const String restDaysTitle = 'Rest days';
  static String daysOff(int days) => days == 1 ? '1 day' : '$days days';
  static String restDaysDetail(int matching, int records) =>
      'off before $matching of your $records records';
  static const String streakTitle = 'Streak';
  static String weeks(int weeks) => '$weeks wk';
  static String streakDetail(int current) =>
      'longest run of weeks with training · now $current';

  // Which pull wins
  static const String pullOrderTitle = 'Which pull wins';
  static const List<String> pullOrdinals = [
    '1st',
    '2nd',
    '3rd',
    '4th or later'
  ];
  static String pullOrderValue(String ordinal) => '$ordinal pull';
  static String pullOrderDetail(int count, int total) =>
      'is your strongest $count of $total times';
  static String pullOrderLeftOut(int tests) => tests == 1
      ? '1 test without readable force data is left out'
      : '$tests tests without readable force data are left out';
  static String pullOrderBarLabel(String ordinal, int count, int total) =>
      '$ordinal pull strongest $count of $total times';

  // Rests
  static const String restsTitle = 'Rests';
  static const String restsShort = 'short';
  static const String restsLong = 'long';
  static const String onTime = 'On time';
  static String restsDetail(String planned, String taken) =>
      'Planned $planned · taken $taken on average';

  // Session length
  static const String lengthTitle = 'Session length';
  static const String longerSign = '+';
  static const String shorterSign = '−';
  static String lengthDetail(String planned, String real) =>
      'Planned $planned · took $real on average, full workouts only';

  // Page states
  static const String noDataTitle = 'No numbers yet';
  static const String noDataMessage =
      'Finish a workout or a max pull test and your numbers start here.';
  static const String moreLater = 'More numbers appear as you train.';
  static String loadError(Object error) =>
      'Couldn\'t load your numbers: $error';
  static String maxPullUnreadable(int count) => count == 1
      ? '1 max pull test can\'t be read and is left out'
      : '$count max pull tests can\'t be read and are left out';
}
