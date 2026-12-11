import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../analytics/presentation/providers/max_pull_trend_providers.dart';
import '../../../analytics/presentation/providers/training_history_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/stats_local_datasource.dart';
import '../../data/repositories/stats_repository_impl.dart';
import '../../domain/entities/stats_entities.dart';
import '../../domain/entities/stats_inputs.dart';
import '../../domain/repositories/stats_repository.dart';
import '../../domain/services/best_times_service.dart';
import '../../domain/services/lifetime_stats_service.dart';
import '../../domain/services/pull_order_extractor.dart';
import '../../domain/services/records_service.dart';
import '../../domain/services/session_habits_service.dart';
import '../../domain/usecases/get_pull_order_stat_usecase.dart';
import '../../domain/usecases/watch_training_runs_usecase.dart';

part 'stats_providers.g.dart';

@Riverpod(keepAlive: true)
StatsLocalDataSource statsLocalDataSource(Ref ref) => StatsLocalDataSource();

/// Kept for the app's lifetime: it holds the decoded tests.
@Riverpod(keepAlive: true)
StatsRepository statsRepository(Ref ref) {
  return StatsRepositoryImpl(
    ref.watch(statsLocalDataSourceProvider),
    ref.watch(maxPullTrendLocalDataSourceProvider),
    const PullOrderExtractor(),
  );
}

@riverpod
WatchTrainingRunsUseCase watchTrainingRunsUseCase(Ref ref) {
  return WatchTrainingRunsUseCase(
    ref.watch(trainingHistoryRepositoryProvider),
    ref.watch(sessionPerformanceCalculatorProvider),
  );
}

@riverpod
GetPullOrderStatUseCase getPullOrderStatUseCase(Ref ref) {
  return GetPullOrderStatUseCase(
    ref.watch(statsRepositoryProvider),
    const SessionHabitsService(),
  );
}

String _userId(Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) throw StateError('Sign in to see your numbers');
  return user.id;
}

/// Every training session with its reps. Updates when one changes.
@riverpod
Stream<TrainingRuns> trainingRuns(Ref ref) {
  return ref.watch(watchTrainingRunsUseCaseProvider)(_userId(ref));
}

/// Every max pull test, without force samples. Updates when one changes.
@riverpod
Stream<MaxPullTestsRead> statsMaxPullTests(Ref ref) {
  return ref.watch(statsRepositoryProvider).watchMaxPullTests(_userId(ref));
}

/// Both inputs, read together so an error in either is reported (the
/// first one), never left unhandled.
Future<(TrainingRuns, MaxPullTestsRead)> _runsAndTests(Ref ref) async {
  final results = await Future.wait<Object>([
    ref.watch(trainingRunsProvider.future),
    ref.watch(statsMaxPullTestsProvider.future),
  ]);
  return (results[0] as TrainingRuns, results[1] as MaxPullTestsRead);
}

/// All-time training totals, for the Home card, the Profile row and the
/// page.
@riverpod
Future<LifetimeTotals> lifetimeTotals(Ref ref) async {
  final runs = await ref.watch(trainingRunsProvider.future);
  return const LifetimeStatsService()
      .calculate(runs.runs.map((run) => run.performance).toList());
}

@riverpod
Future<RecordsEntity> statsRecords(Ref ref) async {
  final (runs, tests) = await _runsAndTests(ref);
  return const RecordsService().calculate(runs.runs, tests.tests);
}

@riverpod
Future<BestTimesEntity> bestTimes(Ref ref) async {
  final (runs, tests) = await _runsAndTests(ref);
  return const BestTimesService().calculate(
    tests: tests.tests,
    activity: [
      for (final run in runs.runs) run.session.completedAt,
      for (final test in tests.tests) test.testedAt,
    ],
    now: DateTime.now(),
  );
}

@riverpod
Future<SessionHabitsEntity> sessionHabits(Ref ref) async {
  final runs = await ref.watch(trainingRunsProvider.future);
  return const SessionHabitsService().calculate(runs.runs);
}

/// Decodes every max pull test's force samples, so it is only watched by
/// the page, never by Home.
@riverpod
Future<PullOrderStat?> pullOrderStat(Ref ref) async {
  final userId = _userId(ref);
  final useCase = ref.watch(getPullOrderStatUseCaseProvider);
  final tests = await ref.watch(statsMaxPullTestsProvider.future);
  return useCase(userId, tests.tests);
}
