/// Copy for the home feature screens.
abstract final class HomeStrings {
  static const String failedToSaveWidgetOrder = 'Failed to save widget order';
  static const String failedToLoadWidgetOrder =
      "Couldn't load your card order";
  static const String welcomeBack = 'Welcome back';
  static String welcomeBackName(String name) => 'Welcome back, $name';
  static const String discoverAndConnectToYour =
      'Discover and connect to your Forma training device.';
  static const String chartSettings = 'Chart Settings';
  static const String dateRange = 'Date Range';
  static const String apply = 'Apply';
  static const String deviceUsage = 'Device usage';
  static const String errorLoadingChart = "Couldn't load this chart";
  static const String noDeviceData = 'No device data';
  static const String calendarLoadFailed = "Couldn't load your training days";
  static const String calendarTemporarilyUnavailable =
      'Calendar temporarily unavailable';
  static const String noDevicesSelected = 'No device chosen';
  static const String chooseDeviceAbove = 'Choose a device above';
  static const String noTrainingData = 'No training data';
  static const String bestMaxPull = 'Best max pull';
  static const String maxPull = 'Max pull';
  static const String chooseDevice = 'Choose a device';
  static String deviceChoiceNotSaved(Object error) =>
      'Your device choice could not be saved: $error';
  static const String noData = 'No data';
  static const String noValueDash = '--';
  static String bestMaxPullFailed(String reason) =>
      "Couldn't load your best max pull: $reason";
  static const String handNotTested = 'not tested';
  static const String leftShort = 'L';
  static const String rightShort = 'R';
  static String lineEnd(String hand, String value) => '$hand $value';
  static const String sessionRatingSettings = 'Session Rating Settings';
  static const String sessionRatings = 'Session ratings';
  static String totalSessions(int count) =>
      count == 1 ? '1 total session' : '$count total sessions';
  static const String ratingVeryEasy = 'Very easy';
  static const String ratingEasy = 'Easy';
  static const String ratingModerate = 'Moderate';
  static const String ratingHard = 'Hard';
  static const String ratingVeryHard = 'Very hard';
  static const String noSessionData = 'No session data';
}
