import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/max_pull_trend_local_datasource.dart';
import '../../data/repositories/max_pull_trend_repository_impl.dart';
import '../../domain/entities/max_pull_trend_entity.dart';
import '../../domain/repositories/max_pull_trend_repository.dart';
import '../../domain/services/max_pull_metrics_extractor.dart';
import '../../domain/usecases/watch_max_pull_trend_usecase.dart';

part 'max_pull_trend_providers.g.dart';

@Riverpod(keepAlive: true)
MaxPullTrendLocalDataSource maxPullTrendLocalDataSource(Ref ref) {
  return MaxPullTrendLocalDataSource();
}

/// Kept for the app's lifetime: it holds the decoded tests.
@Riverpod(keepAlive: true)
MaxPullTrendRepository maxPullTrendRepository(Ref ref) {
  return MaxPullTrendRepositoryImpl(
    ref.watch(maxPullTrendLocalDataSourceProvider),
    const MaxPullMetricsExtractor(),
  );
}

@riverpod
WatchMaxPullTrendUseCase watchMaxPullTrendUseCase(Ref ref) {
  return WatchMaxPullTrendUseCase(ref.watch(maxPullTrendRepositoryProvider));
}

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when there are none. Updates when a test changes.
@riverpod
Stream<MaxPullTrendEntity?> maxPullTrend(Ref ref, String? deviceId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(watchMaxPullTrendUseCaseProvider)(user.id, deviceId);
}
