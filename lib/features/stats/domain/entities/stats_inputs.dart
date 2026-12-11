import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../../../analytics/domain/entities/training_breakdown_analytics_entity.dart';
import '../../../analytics/domain/entities/training_session_analytics_entity.dart';

/// One structured training session: the saved row, what it achieved and its
/// recorded reps (rests included) in set and rep order.
class TrainingRun {
  const TrainingRun({
    required this.session,
    required this.performance,
    required this.reps,
  });

  final TrainingSessionAnalyticsEntity session;
  final SessionPerformanceEntity performance;
  final List<TrainingBreakdownAnalyticsEntity> reps;
}

/// Every readable training session, newest first. Sessions whose rows can't
/// be read, or don't match their plan, are counted instead.
class TrainingRuns {
  const TrainingRuns({required this.runs, required this.unreadableCount});

  final List<TrainingRun> runs;
  final int unreadableCount;
}

/// One max pull test without its force samples.
class MaxPullStatTest {
  const MaxPullStatTest({
    required this.id,
    required this.testedAt,
    required this.deviceId,
    required this.deviceName,
    required this.leftKg,
    required this.rightKg,
  });

  final String id;

  /// Local time of the test.
  final DateTime testedAt;

  /// Null when no edge was picked for the test.
  final String? deviceId;

  /// Edge name kept with the test; null when it kept none.
  final String? deviceName;

  /// Each hand's max. 0 means that hand was not tested.
  final double leftKg;
  final double rightKg;

  /// The stronger tested hand's max; 0 when neither hand was tested.
  double get bestKg => leftKg > rightKg ? leftKg : rightKg;
}

/// Max pull tests read for the stats, newest first. Rows that can't be read
/// are counted.
class MaxPullTestsRead {
  const MaxPullTestsRead({required this.tests, required this.unreadableCount});

  final List<MaxPullStatTest> tests;
  final int unreadableCount;
}

/// Where each hand's strongest pull came in a max pull test.
class PullOrder {
  const PullOrder({
    required this.leftPulls,
    required this.rightPulls,
    this.leftBest,
    this.rightBest,
  });

  /// Pulls each hand made.
  final int leftPulls;
  final int rightPulls;

  /// 1-based position of the hand's strongest pull among its own pulls;
  /// null when the hand did not pull.
  final int? leftBest;
  final int? rightBest;
}
