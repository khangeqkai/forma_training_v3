import '../entities/stats_entities.dart';
import '../entities/stats_inputs.dart';

/// When the user pulls strongest and how they train across the week.
///
/// Edges differ a lot, so a test is compared with the user's usual on the
/// same edge: its stronger hand's max divided by the mean of that edge's
/// tests. Tests with no edge, and edges with a single test, are left out.
class BestTimesService {
  const BestTimesService();

  /// A slot (part of the day, weekday) needs this many tests to count, and
  /// at least two slots must count before one can be called the strongest.
  static const int minTestsPerSlot = 2;

  /// Fewer records say nothing about rest days.
  static const int minRecords = 2;

  /// [activity]: when every session of any kind took place, local time.
  BestTimesEntity calculate({
    required List<MaxPullStatTest> tests,
    required List<DateTime> activity,
    required DateTime now,
  }) {
    final relative = _relativeToUsual(tests);
    return BestTimesEntity(
      timeOfDay: _strongest(relative, (time) => DayPart.of(time)),
      weekday: _strongest(relative, (time) => time.weekday),
      mostTrainedWeekday: _mostTrainedWeekday(activity),
      restBeforeRecord: _restBeforeRecord(tests, activity),
      streak: _streak(activity, now),
    );
  }

  /// Each test's best against the mean of its edge's tests (1.04 = 4% above).
  List<(DateTime, double)> _relativeToUsual(List<MaxPullStatTest> tests) {
    final byDevice = <String, List<MaxPullStatTest>>{};
    for (final test in tests) {
      final device = test.deviceId;
      if (device == null || test.bestKg <= 0) continue;
      byDevice.putIfAbsent(device, () => []).add(test);
    }
    final relative = <(DateTime, double)>[];
    for (final deviceTests in byDevice.values) {
      if (deviceTests.length < 2) continue;
      final mean = deviceTests.fold<double>(0, (sum, t) => sum + t.bestKg) /
          deviceTests.length;
      for (final test in deviceTests) {
        relative.add((test.testedAt, test.bestKg / mean));
      }
    }
    return relative;
  }

  StrongestSlot<T>? _strongest<T>(
    List<(DateTime, double)> relative,
    T Function(DateTime time) slotOf,
  ) {
    final bySlot = <T, List<double>>{};
    for (final (time, ratio) in relative) {
      bySlot.putIfAbsent(slotOf(time), () => []).add(ratio);
    }
    final percent = <T, double>{
      for (final entry in bySlot.entries)
        if (entry.value.length >= minTestsPerSlot)
          entry.key:
              (entry.value.reduce((a, b) => a + b) / entry.value.length - 1) *
                  100,
    };
    if (percent.length < 2) return null;
    final best =
        percent.entries.reduce((a, b) => b.value > a.value ? b : a).key;
    return StrongestSlot(best: best, percentBySlot: percent);
  }

  int? _mostTrainedWeekday(List<DateTime> activity) {
    if (activity.isEmpty) return null;
    final counts = <int, int>{};
    for (final time in activity) {
      counts[time.weekday] = (counts[time.weekday] ?? 0) + 1;
    }
    var best = DateTime.monday;
    for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
      if ((counts[day] ?? 0) > (counts[best] ?? 0)) best = day;
    }
    return best;
  }

  /// A record is a test where a hand beat its best on that edge; the first
  /// test on an edge sets the bar and is not one.
  RestBeforeRecord? _restBeforeRecord(
    List<MaxPullStatTest> tests,
    List<DateTime> activity,
  ) {
    final days = activity.map(_day).toSet().toList()..sort();
    final oldestFirst = [...tests]
      ..sort((a, b) => a.testedAt.compareTo(b.testedAt));
    final bests = <(String, bool), double>{};
    final daysOffCounts = <int, int>{};
    var records = 0;
    for (final test in oldestFirst) {
      final device = test.deviceId;
      if (device == null) continue;
      var isRecord = false;
      for (final (isLeft, kg) in [(true, test.leftKg), (false, test.rightKg)]) {
        if (kg <= 0) continue;
        final previous = bests[(device, isLeft)];
        if (previous != null && kg > previous) isRecord = true;
        if (previous == null || kg > previous) bests[(device, isLeft)] = kg;
      }
      if (!isRecord) continue;
      final day = _day(test.testedAt);
      final before = days.lastWhere((d) => d.isBefore(day), orElse: () => day);
      if (before == day) continue;
      final daysOff = day.difference(before).inDays - 1;
      daysOffCounts[daysOff] = (daysOffCounts[daysOff] ?? 0) + 1;
      records++;
    }
    if (records < minRecords) return null;
    // The most common gap; on a tie, the shorter one.
    final mode = daysOffCounts.entries.reduce((a, b) =>
        b.value > a.value || (b.value == a.value && b.key < a.key) ? b : a);
    return RestBeforeRecord(
        daysOff: mode.key, matching: mode.value, records: records);
  }

  TrainingStreak? _streak(List<DateTime> activity, DateTime now) {
    if (activity.isEmpty) return null;
    final weeks = activity.map(_weekStart).toSet().toList()..sort();
    var longest = 1;
    var run = 1;
    for (var i = 1; i < weeks.length; i++) {
      run = weeks[i].difference(weeks[i - 1]).inDays == 7 ? run + 1 : 1;
      if (run > longest) longest = run;
    }
    final thisWeek = _weekStart(now);
    final lastWeek = thisWeek.subtract(const Duration(days: 7));
    final weekSet = weeks.toSet();
    var current = 0;
    var week = weekSet.contains(thisWeek) ? thisWeek : lastWeek;
    while (weekSet.contains(week)) {
      current++;
      week = week.subtract(const Duration(days: 7));
    }
    return TrainingStreak(longestWeeks: longest, currentWeeks: current);
  }

  /// The local calendar day, as a UTC date so day arithmetic ignores
  /// daylight-saving changes.
  static DateTime _day(DateTime time) =>
      DateTime.utc(time.year, time.month, time.day);

  static DateTime _weekStart(DateTime time) {
    final day = _day(time);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }
}
