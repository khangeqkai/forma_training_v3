import '../../../analytics/data/datasources/max_pull_trend_local_datasource.dart';
import '../../domain/entities/stats_inputs.dart';
import '../../domain/repositories/stats_repository.dart';
import '../../domain/services/pull_order_extractor.dart';
import '../datasources/stats_local_datasource.dart';

class StatsRepositoryImpl implements StatsRepository {
  StatsRepositoryImpl(this._localDataSource, this._blobs, this._extractor);

  final StatsLocalDataSource _localDataSource;
  final MaxPullTrendLocalDataSource _blobs;
  final PullOrderExtractor _extractor;

  /// Decoded tests. A saved test's samples never change, so each is decoded
  /// once. Only successes are kept: a failure may be temporary (samples not
  /// synced yet) and is tried again next time.
  final Map<String, PullOrder> _decoded = {};

  @override
  Stream<MaxPullTestsRead> watchMaxPullTests(String userId) =>
      _localDataSource.watchMaxPullTests(userId);

  @override
  Future<PullOrder> getPullOrder(String userId, String testId) async {
    final cached = _decoded[testId];
    if (cached != null) return cached;
    final blob = await _blobs.getStoredBlob(userId, testId);
    if (blob == null) {
      throw const FormatException('This test has no force samples');
    }
    final order = await _extractor.extract(blob);
    _decoded[testId] = order;
    return order;
  }
}
