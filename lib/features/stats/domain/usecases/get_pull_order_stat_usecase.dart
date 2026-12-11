import '../entities/stats_entities.dart';
import '../entities/stats_inputs.dart';
import '../repositories/stats_repository.dart';
import '../services/session_habits_service.dart';

/// Which max pull attempt tends to be the strongest, over every test.
/// Tests whose force samples can't be read are counted, not guessed at.
class GetPullOrderStatUseCase {
  const GetPullOrderStatUseCase(this._repository, this._service);

  final StatsRepository _repository;
  final SessionHabitsService _service;

  Future<PullOrderStat?> call(
      String userId, List<MaxPullStatTest> tests) async {
    final orders = <PullOrder>[];
    var leftOut = 0;
    // One at a time: each decode is a background isolate.
    for (final test in tests) {
      try {
        orders.add(await _repository.getPullOrder(userId, test.id));
      } on Exception {
        leftOut++;
      }
    }
    return _service.pullOrder(orders, leftOut);
  }
}
