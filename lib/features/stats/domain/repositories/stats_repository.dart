import '../entities/stats_inputs.dart';

/// Max pull data for the user's stats.
abstract class StatsRepository {
  /// Every max pull test without force samples, newest first, re-emitted
  /// whenever a test is saved, edited or deleted.
  Stream<MaxPullTestsRead> watchMaxPullTests(String userId);

  /// Where each hand's strongest pull came in one test. Throws when the
  /// test has no readable force samples.
  Future<PullOrder> getPullOrder(String userId, String testId);
}
