/// Copy for the analytics feature.
abstract final class AnalyticsStrings {
  static const String analytics = 'Analytics';
  static const String sessionAnalytics = 'Session Analytics';
  static const String sessionNotFound = 'This session no longer exists.';
  static const String summary = 'Summary';
  static const String chart = 'Pulls';
  static const String trainingSessionAnalytics = 'Training Session Analytics';
  static const String analysisWindow = 'Analysis Window';
  static const String timeWindowForCalculatingSustainableForce =
      'Time window for calculating "Sustainable Force" metric. Longer windows measure endurance capacity, shorter windows measure explosive power sustainability.';
  static const String noTemporalDataAvailable2 = 'No Temporal Data Available';
  static const String completeATrainingSessionWithHigh =
      'Complete a training session with high-frequency\ndata collection to view detailed force curves';
  static const String errorLoadingData = 'Error Loading Data';
  static const String contactStrength = 'Contact Strength';
  static const String earlyExplosiveForceGeneration0200ms =
      'Early explosive force generation (0-200ms)';
  static const String measuresHowQuicklyYouGenerateForce =
      'Measures how quickly you generate force from initial contact. Higher RFD indicates more explosive power.';
  static const String insufficientDataForContactStrengthAnalysis =
      'Insufficient data for contact strength analysis';
  static const String noDataAvailable = 'No data available';
  static const String deleteSession = 'Delete Session';
  static const String areYouSureYouWantTo =
      'Are you sure you want to delete this session?';
  static const String thisActionCannotBeUndone =
      'This action cannot be undone.';
  static const String deleteTrainingSession = 'Delete Training Session';
  static const String deleteSessionFailed =
      "This session couldn't be deleted. Please try again.";
  static const String areYouSureYouWantTo2 =
      'Are you sure you want to delete this training session?';
  static const String editNote = 'Edit Note';
  static const String repMetrics = 'Rep Metrics';
  static const String outcome = 'Outcome: ';
  static const String noPullsDetectedInThisSession =
      'No pulls detected in this session';
  static const String pullsAreDetectedWhenForceExceeds =
      'Pulls are detected when force exceeds 5kg';
  static const String failedToDetectPulls = 'Failed to detect pulls';
  static const String peakForce = 'Peak force';
  static String rateAt100ms(String rateUnit) => '$rateUnit @100ms';
  static String rateAt200ms(String rateUnit) => '$rateUnit @200ms';
  static const String nA = 'N/A';
  static const String risingPhase = 'Rising Phase';
  static String rateRising70100(String rateUnit) => '$rateUnit (70-100%)';
  static const String timeNearPeak = 'Time Near Peak';
  static const String seconds = 'seconds';
  static const String overview = 'Overview';
  static const String forceDevelopmentFrom70To100 =
      'Force development from 70% to 100% of peak';
  static const String measuresHowQuicklyYouDevelopForce =
      'Measures how quickly you develop force in the final push to peak. Higher RFD indicates better explosive strength.';
  static const String insufficientDataForRisingPhaseAnalysis =
      'Insufficient data for rising phase analysis';
  static const String filterSessions = 'Filter Sessions';
  static const String clearAll = 'Clear All';
  static const String apply = 'Apply';
  static const String selectSessionRating = 'Select session rating';
  static const String errorLoadingDevices = 'Error loading devices';
  static const String selectDevice = 'Select device';
  static const String sessionNotes = 'Session Notes';
  static const String noNotesAddedYetTapThe =
      'No notes added yet. Tap the edit button to add notes.';
  static const String notesSavedSuccessfully = 'Notes saved successfully';
  static const String anErrorOccurredWhileSavingNotes =
      'An error occurred while saving notes';
  static const String sessionPerformanceSummary = 'Session Performance Summary';
  static const String noPulls = 'No pulls';
  static const String bestMetrics = 'Best per hand';
  static const String sessionAverages = 'Averages';
  static const String left = 'Left';
  static const String right = 'Right';
  static const String youVeReachedTheEndOf =
      'You\'ve reached the end of your sessions';
  static const String errorLoadingSessions = 'Error loading sessions';
  static const String noSessionsYet = 'No sessions yet';
  static const String completeAMaxPullSessionTo =
      'Complete a max pull session to see your analytics';
  static const String noTrainingSessionsYet = 'No Training Sessions Yet';
  static const String completeATrainingSessionToSee =
      'Complete a training session to see your analytics';
  static const String noteOverlappingColorsShowSimultaneousPhases =
      'Note: Overlapping colors show simultaneous phases (e.g., green = rising + holding)';
  static const String noDataToDisplay = 'No data to display';
  static const String sustainableForce = 'Sustainable Force';
  static const String bestAverageForceInSelectedTime =
      'Best average force in selected time window';
  static const String showsTheHighestAverageForceYou =
      'Shows the highest average force you maintained during the selected time window. Higher values indicate better strength endurance.';
  static const String insufficientDataForSustainableForceAnalysis =
      'Insufficient data for sustainable force analysis';
  static const String forceRecordingDamaged =
      'The force recording of this session is damaged and can\'t be shown. '
      'The max pull values below were saved separately.';
  static const String failedToDecodeTemporalData =
      'Failed to decode temporal data';
  static const String timeRange = 'Time Range:';
  static const String durationAbove90OfPeakForce =
      'Duration above 90% of peak force';
  static const String measuresHowLongYouMaintainNear =
      'Measures how long you maintain near-maximum force. Longer durations indicate better strength endurance.';
  static const String insufficientDataForTimeNearPeak =
      'Insufficient data for time near peak analysis';
  static const String failedToLoadSessionData = 'Failed to load session data';
  static const String sessionSummary = 'Session Summary';

  static String maxPullOn(String date) => 'Max Pull - $date';
  static String unreadableSessions(int n) => n == 1
      ? '1 session could not be read and is not shown.'
      : '$n sessions could not be read and are not shown.';
  static String loadMoreFailed(String error) =>
      'More sessions could not be loaded: $error';
  static String deviceLabel(String name) => 'Device: $name';
  static String completedOn(String date) => 'Completed: $date';
  static String durationLabel(String duration) => 'Duration: $duration';
  static String setAndRep(int set, int rep) => 'Set $set, Rep $rep';
  static String pullNumber(int n) => 'Pull #$n';
  static String abovePercentOfPeak(int percent) => 'Above $percent% of peak';
  static String failedToSaveNotes(String message) =>
      'Failed to save notes: $message';
  static String totalPulls(int n) => 'Total Pulls: $n';
  static String pullDurationNote(String seconds) =>
      'Pull duration: ${seconds}s \u2022 Longer windows measure endurance, '
      'shorter windows measure explosive sustainability';
  static const String restLabel = 'Rest';
  static String repName(int n) => 'Rep $n';
  static String setName(int n) => 'Set $n';
  static String setShort(int n) => 'S$n';
  static String percentLabel(int n) => '$n%';
  static const String leftHand = 'Left Hand';
  static const String rightHand = 'Right Hand';
  static String targetUnavailable(String reason) => '(no target: $reason)';
  static String expectedStrengthFailed(Object? error) =>
      "Couldn't work out the expected strength for your grade: $error";
  static const String anyDevice = 'Any';
  static const String removeFilter = 'Remove filter';

  /// Label of the active date range chip, e.g. "Nov 1 – Nov 30". Dates
  /// outside [currentYear] carry their year ("Nov 1, 2024").
  static String dateRangeChip(DateTime? start, DateTime? end,
      {required int currentYear}) {
    String day(DateTime date) => date.year == currentYear
        ? '${_months[date.month - 1]} ${date.day}'
        : '${_months[date.month - 1]} ${date.day}, ${date.year}';
    if (start != null && end != null) return '${day(start)} – ${day(end)}';
    if (start != null) return 'From ${day(start)}';
    if (end != null) return 'Until ${day(end)}';
    throw ArgumentError('A date range chip needs a start or an end date');
  }

  /// A date in the filter dialog, e.g. "Nov 01, 2026".
  static String filterDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, '
      '${date.year}';

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const String noDataToAnalyze = 'No data to analyze';
  static const String statusDone = 'Done';
  static const String statusFailed = 'Failed';
  static String setOfTotal(int set, int total) => 'Set $set/$total';
  static const String statusSkipped = 'Skipped';
  static String sessionWhenAndWhere(String when, String? device) =>
      device == null ? when : '$when • $device';
  static String deviceWithSize(String name, int sizeMm) => '$name $sizeMm mm';
  static const String sustainable = 'Sustainable';

  // Session list rows
  static const String maxPullTitle = 'Max pull';
  static const String bestHand = 'best hand';
  static const String repsLabel = 'reps';

  /// "9 Dec", with the year ("9 Dec 2025") when not in [currentYear].
  static String rowDate(DateTime date, {required int currentYear}) {
    final day = '${date.day} ${_months[date.month - 1]}';
    return date.year == currentYear ? day : '$day ${date.year}';
  }

  /// The quiet line of a list row: "9 Dec · Due True Edge · Moderate".
  static String sessionRowDetail(
          {required String date, String? device, String? rating}) =>
      [date, if (device != null) device, if (rating != null) rating].join(' \u00B7 ');

  // Max pull summary
  static String againstGrade(String grade) => 'Against $grade';

  /// "+13% vs 7a" / "\u221213% vs 7a".
  static String versusGrade(int percent, String grade) =>
      '${percent >= 0 ? '+' : '\u2212'}${percent.abs()}% vs $grade';

  /// The dashed expected-strength line: "7a \u00B7 40.0 kg".
  static String referenceLine(String grade, String force) =>
      '$grade \u00B7 $force';
  static const String notTested = 'Not tested';
  static const String handGapTitle = 'Gap between hands';
  static const String leftHandWeaker = 'left hand weaker';
  static const String rightHandWeaker = 'right hand weaker';
  static const String handsEqual = 'hands equal';

  // Training session overview
  static const String avgForceColumn = 'avg force';
  static String repDurations(String actual, String target) =>
      '$actual / $target s';
  static String failedRepDurations(String actual, String target) =>
      'Failed \u00B7 $actual / $target s';

  /// "1:00 rest" for a planned rest of [seconds].
  static String restDivider(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} rest';
}
