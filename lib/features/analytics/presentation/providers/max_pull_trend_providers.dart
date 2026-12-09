import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/max_pull_trend_local_datasource.dart';
import '../../domain/entities/max_pull_trend_entity.dart';
import '../../domain/services/max_pull_metrics_extractor.dart';

part 'max_pull_trend_providers.g.dart';

/// Tests shown in the Analytics trends header.
const int maxPullTrendTestCount = 8;

@riverpod
MaxPullTrendLocalDataSource maxPullTrendLocalDataSource(Ref ref) {
  return MaxPullTrendLocalDataSource();
}

/// One test's strength numbers, worked out from its force samples. Kept
/// for the app's lifetime: a saved test's samples never change, so each is
/// decoded once.
@Riverpod(keepAlive: true)
Future<MaxPullSessionMetrics> maxPullSessionMetrics(
  Ref ref,
  String sessionId,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) throw StateError('Sign in to read max pull tests');
  final blob = await ref
      .read(maxPullTrendLocalDataSourceProvider)
      .getStoredBlob(user.id, sessionId);
  if (blob == null) {
    throw const FormatException('This test has no force samples');
  }
  return const MaxPullMetricsExtractor().extract(blob);
}

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when the user has no tests on any device.
@riverpod
Future<MaxPullTrendEntity?> maxPullTrend(Ref ref, String? deviceId) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final dataSource = ref.watch(maxPullTrendLocalDataSourceProvider);

  final device =
      deviceId ?? (await dataSource.getLatestTest(user.id))?.deviceId;
  if (device == null) return null;

  final rows =
      await dataSource.getRecentTests(user.id, device, maxPullTrendTestCount);
  if (rows.isEmpty) return null;

  final points = <MaxPullTrendPoint>[];
  var unreadable = 0;
  for (final row in rows.reversed) {
    try {
      final metrics =
          await ref.watch(maxPullSessionMetricsProvider(row.id).future);
      points.add(MaxPullTrendPoint(
        sessionId: row.id,
        createdAt: row.createdAt,
        metrics: metrics,
      ));
    } on Object {
      // Counted and shown to the user, never dropped silently.
      unreadable++;
    }
  }

  return MaxPullTrendEntity(
    deviceId: device,
    deviceName: rows.first.deviceName,
    testCount: rows.length,
    points: points,
    unreadableCount: unreadable,
  );
}
