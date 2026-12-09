import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/max_pull_trend_entity.dart';
import 'package:forma_training/features/analytics/domain/repositories/max_pull_trend_repository.dart';
import 'package:forma_training/features/analytics/domain/usecases/watch_max_pull_trend_usecase.dart';

class _Repository implements MaxPullTrendRepository {
  _Repository(this.rows, {this.broken = const {}});

  final List<List<MaxPullTrendTestRow>> rows;
  final Set<String> broken;

  @override
  Stream<List<MaxPullTrendTestRow>> watchRecentTests(
          String userId, String? deviceId, int limit) =>
      Stream.fromIterable(rows);

  @override
  Future<MaxPullSessionMetrics> getSessionMetrics(
      String userId, String sessionId) async {
    if (broken.contains(sessionId)) {
      throw const FormatException('unreadable samples');
    }
    return const MaxPullSessionMetrics(left: null, right: null);
  }
}

MaxPullTrendTestRow _row(String id, int day) => MaxPullTrendTestRow(
      id: id,
      createdAt: DateTime.utc(2026, 11, day),
      deviceId: 'edge-20',
      deviceName: 'Edge 20',
    );

void main() {
  test('oldest first, unreadable tests counted', () async {
    final useCase = WatchMaxPullTrendUseCase(_Repository([
      [_row('c', 20), _row('b', 10), _row('a', 1)],
    ], broken: {
      'b'
    }));

    final trend = await useCase('u1', null).first;

    expect(trend!.points.map((p) => p.sessionId), ['a', 'c']);
    expect(trend.unreadableCount, 1);
    expect(trend.testCount, 3);
    expect(trend.deviceId, 'edge-20');
  });

  test('updates when the tests change, and is null with none', () async {
    final useCase = WatchMaxPullTrendUseCase(_Repository([
      [_row('a', 1)],
      [_row('b', 2), _row('a', 1)],
      [],
    ]));

    final trends = await useCase('u1', 'edge-20').toList();

    expect(trends[0]!.points, hasLength(1));
    expect(trends[1]!.points, hasLength(2));
    expect(trends[2], isNull);
  });
}
