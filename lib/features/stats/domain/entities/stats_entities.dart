import '../../../analytics/domain/services/rep_hand_resolver.dart';

/// Lifetime totals of structured training. Skipped reps are not counted,
/// as in every time-under-load figure.
class LifetimeTotals {
  const LifetimeTotals({
    required this.secondsUnderLoad,
    required this.workoutCount,
    required this.leftReps,
    required this.rightReps,
    required this.loadKgSeconds,
  });

  final double secondsUnderLoad;

  /// Readable training sessions.
  final int workoutCount;

  /// Work reps hung on each hand.
  final int leftReps;
  final int rightReps;

  /// Average force times duration, added up over every rep (kg·s).
  final double loadKgSeconds;

  bool get hasTraining => secondsUnderLoad > 0;
}

/// The highest force the user has recorded, in a test or a rep.
class ForceRecord {
  const ForceRecord({
    required this.kg,
    required this.hand,
    required this.deviceName,
    required this.at,
  });

  final double kg;
  final TrainingHand hand;

  /// Edge name kept with the test or session; null when it kept none.
  final String? deviceName;
  final DateTime at;
}

/// The single rep with the longest time at or above target.
class OnTargetRecord {
  const OnTargetRecord({
    required this.seconds,
    required this.workoutName,
    required this.at,
  });

  final double seconds;
  final String workoutName;
  final DateTime at;
}

/// The workout run most often.
class RepeatedWorkout {
  const RepeatedWorkout({
    required this.name,
    required this.runs,
    required this.firstRunAt,
  });

  /// Name at its latest run.
  final String name;
  final int runs;
  final DateTime firstRunAt;
}

/// Sessions where every rep was done.
class CleanSessions {
  const CleanSessions({
    required this.clean,
    required this.total,
    required this.bestRun,
  });

  final int clean;
  final int total;

  /// Most clean sessions in a row.
  final int bestRun;

  int get percent => (clean * 100 / total).round();
}

class RecordsEntity {
  const RecordsEntity({
    this.highestForce,
    this.longestOnTarget,
    this.mostRepeated,
    this.cleanSessions,
  });

  final ForceRecord? highestForce;
  final OnTargetRecord? longestOnTarget;
  final RepeatedWorkout? mostRepeated;
  final CleanSessions? cleanSessions;

  bool get isEmpty =>
      highestForce == null &&
      longestOnTarget == null &&
      mostRepeated == null &&
      cleanSessions == null;
}

/// Parts of the day, by local hour.
enum DayPart {
  morning,
  midday,
  afternoon,
  evening,
  night;

  static DayPart of(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 11) return DayPart.morning;
    if (hour >= 11 && hour < 14) return DayPart.midday;
    if (hour >= 14 && hour < 18) return DayPart.afternoon;
    if (hour >= 18 && hour < 23) return DayPart.evening;
    return DayPart.night;
  }
}

/// How max pulls in each slot (part of the day, weekday) compare with the
/// user's usual on the same edge, in percent (+4 = 4% above usual). Slots
/// with too few tests are left out.
class StrongestSlot<T> {
  const StrongestSlot({required this.best, required this.percentBySlot});

  final T best;
  final Map<T, double> percentBySlot;

  double get bestPercent => percentBySlot[best]!;
}

/// Rest days before the tests that set a new best.
class RestBeforeRecord {
  const RestBeforeRecord({
    required this.daysOff,
    required this.matching,
    required this.records,
  });

  /// The most common number of days off before a record.
  final int daysOff;

  /// Records that came after [daysOff] days off.
  final int matching;
  final int records;
}

/// Weeks in a row (Monday to Sunday) with at least one session.
class TrainingStreak {
  const TrainingStreak(
      {required this.longestWeeks, required this.currentWeeks});

  final int longestWeeks;

  /// The run that includes this week or last week; 0 when neither has one.
  final int currentWeeks;
}

class BestTimesEntity {
  const BestTimesEntity({
    this.timeOfDay,
    this.weekday,
    this.mostTrainedWeekday,
    this.restBeforeRecord,
    this.streak,
  });

  final StrongestSlot<DayPart>? timeOfDay;

  /// Weekdays as [DateTime.monday] … [DateTime.sunday].
  final StrongestSlot<int>? weekday;

  /// The weekday with the most sessions of any kind.
  final int? mostTrainedWeekday;
  final RestBeforeRecord? restBeforeRecord;
  final TrainingStreak? streak;
}

/// Which of a hand's pulls was its strongest, counted over max pull tests:
/// [counts] holds 1st, 2nd, 3rd and 4th-or-later.
class PullOrderStat {
  const PullOrderStat({required this.counts, required this.leftOut});

  final List<int> counts;

  /// Tests whose force samples could not be read.
  final int leftOut;

  int get total => counts.fold(0, (sum, count) => sum + count);

  /// Index into [counts] of the most common position (earliest on a tie).
  int get winner {
    var best = 0;
    for (var i = 1; i < counts.length; i++) {
      if (counts[i] > counts[best]) best = i;
    }
    return best;
  }
}

/// Rests as planned against rests as taken, on average.
class RestHabit {
  const RestHabit({
    required this.plannedSeconds,
    required this.takenSeconds,
    required this.rests,
  });

  final double plannedSeconds;
  final double takenSeconds;
  final int rests;
}

/// Workout length as planned against as done, on average, over sessions
/// where every rep was done.
class SessionLengthHabit {
  const SessionLengthHabit({
    required this.plannedSeconds,
    required this.realSeconds,
    required this.sessions,
  });

  final double plannedSeconds;
  final double realSeconds;
  final int sessions;
}

class SessionHabitsEntity {
  const SessionHabitsEntity({this.rests, this.length});

  final RestHabit? rests;
  final SessionLengthHabit? length;
}
