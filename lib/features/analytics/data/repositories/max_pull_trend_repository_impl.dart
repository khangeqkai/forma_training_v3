import '../../domain/entities/max_pull_trend_entity.dart';
import '../../domain/repositories/max_pull_trend_repository.dart';
import '../../domain/services/max_pull_metrics_extractor.dart';
import '../datasources/max_pull_trend_local_datasource.dart';

class MaxPullTrendRepositoryImpl implements MaxPullTrendRepository {
  MaxPullTrendRepositoryImpl(this._localDataSource, this._extractor);

  final MaxPullTrendLocalDataSource _localDataSource;
  final MaxPullMetricsExtractor _extractor;

  /// Decoded tests. A saved test's samples never change, so each is decoded
  /// once. Only successes are kept: a failure may be temporary (samples not
  /// synced yet) and is tried again next time.
  final Map<String, MaxPullSessionMetrics> _decoded = {};

  @override
  Stream<List<MaxPullTrendTestRow>> watchRecentTests(
    String userId,
    String? deviceId,
    int limit,
  ) =>
      _localDataSource.watchRecentTests(userId, deviceId, limit);

  @override
  Future<MaxPullSessionMetrics> getSessionMetrics(
    String userId,
    String sessionId,
  ) async {
    final cached = _decoded[sessionId];
    if (cached != null) return cached;
    final blob = await _localDataSource.getStoredBlob(userId, sessionId);
    if (blob == null) {
      throw const FormatException('This test has no force samples');
    }
    final metrics = await _extractor.extract(blob);
    _decoded[sessionId] = metrics;
    return metrics;
  }
}
