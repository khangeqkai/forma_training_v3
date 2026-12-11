// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$statsLocalDataSourceHash() =>
    r'70c1aad7a5d8ceea6ccd6c8e606928f711d2a208';

/// See also [statsLocalDataSource].
@ProviderFor(statsLocalDataSource)
final statsLocalDataSourceProvider = Provider<StatsLocalDataSource>.internal(
  statsLocalDataSource,
  name: r'statsLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$statsLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StatsLocalDataSourceRef = ProviderRef<StatsLocalDataSource>;
String _$statsRepositoryHash() => r'6b90826e42a9e05afdf969acac2617f6e20293cb';

/// Kept for the app's lifetime: it holds the decoded tests.
///
/// Copied from [statsRepository].
@ProviderFor(statsRepository)
final statsRepositoryProvider = Provider<StatsRepository>.internal(
  statsRepository,
  name: r'statsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$statsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StatsRepositoryRef = ProviderRef<StatsRepository>;
String _$watchTrainingRunsUseCaseHash() =>
    r'890e9d62f312dc9745efaebe68e9d1ea023846f0';

/// See also [watchTrainingRunsUseCase].
@ProviderFor(watchTrainingRunsUseCase)
final watchTrainingRunsUseCaseProvider =
    AutoDisposeProvider<WatchTrainingRunsUseCase>.internal(
  watchTrainingRunsUseCase,
  name: r'watchTrainingRunsUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$watchTrainingRunsUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WatchTrainingRunsUseCaseRef
    = AutoDisposeProviderRef<WatchTrainingRunsUseCase>;
String _$getPullOrderStatUseCaseHash() =>
    r'e3c98da338729691a50ef45c3020729c795f94c8';

/// See also [getPullOrderStatUseCase].
@ProviderFor(getPullOrderStatUseCase)
final getPullOrderStatUseCaseProvider =
    AutoDisposeProvider<GetPullOrderStatUseCase>.internal(
  getPullOrderStatUseCase,
  name: r'getPullOrderStatUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getPullOrderStatUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetPullOrderStatUseCaseRef
    = AutoDisposeProviderRef<GetPullOrderStatUseCase>;
String _$trainingRunsHash() => r'948c446dec40d5956844cf695a380736d1e51b34';

/// Every training session with its reps. Updates when one changes.
///
/// Copied from [trainingRuns].
@ProviderFor(trainingRuns)
final trainingRunsProvider = AutoDisposeStreamProvider<TrainingRuns>.internal(
  trainingRuns,
  name: r'trainingRunsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$trainingRunsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingRunsRef = AutoDisposeStreamProviderRef<TrainingRuns>;
String _$statsMaxPullTestsHash() => r'c38be59101a7841cdbfe10b368af8b0a9bc7a93a';

/// Every max pull test, without force samples. Updates when one changes.
///
/// Copied from [statsMaxPullTests].
@ProviderFor(statsMaxPullTests)
final statsMaxPullTestsProvider =
    AutoDisposeStreamProvider<MaxPullTestsRead>.internal(
  statsMaxPullTests,
  name: r'statsMaxPullTestsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$statsMaxPullTestsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StatsMaxPullTestsRef = AutoDisposeStreamProviderRef<MaxPullTestsRead>;
String _$lifetimeTotalsHash() => r'5c1f26f1508c1ce1a90d8f0d9fd59406aab66ed3';

/// All-time training totals, for the Home card, the Profile row and the
/// page.
///
/// Copied from [lifetimeTotals].
@ProviderFor(lifetimeTotals)
final lifetimeTotalsProvider =
    AutoDisposeFutureProvider<LifetimeTotals>.internal(
  lifetimeTotals,
  name: r'lifetimeTotalsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$lifetimeTotalsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LifetimeTotalsRef = AutoDisposeFutureProviderRef<LifetimeTotals>;
String _$statsRecordsHash() => r'c6a398d3dcaa6190bca8a14f6b0a88ef8f30ab23';

/// See also [statsRecords].
@ProviderFor(statsRecords)
final statsRecordsProvider = AutoDisposeFutureProvider<RecordsEntity>.internal(
  statsRecords,
  name: r'statsRecordsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$statsRecordsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StatsRecordsRef = AutoDisposeFutureProviderRef<RecordsEntity>;
String _$bestTimesHash() => r'b72a24c4fb154260920e464b4727e625e8313bc9';

/// See also [bestTimes].
@ProviderFor(bestTimes)
final bestTimesProvider = AutoDisposeFutureProvider<BestTimesEntity>.internal(
  bestTimes,
  name: r'bestTimesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$bestTimesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BestTimesRef = AutoDisposeFutureProviderRef<BestTimesEntity>;
String _$sessionHabitsHash() => r'417b268b25d40a6c12f8a95467c0360ce614e45a';

/// See also [sessionHabits].
@ProviderFor(sessionHabits)
final sessionHabitsProvider =
    AutoDisposeFutureProvider<SessionHabitsEntity>.internal(
  sessionHabits,
  name: r'sessionHabitsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionHabitsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SessionHabitsRef = AutoDisposeFutureProviderRef<SessionHabitsEntity>;
String _$pullOrderStatHash() => r'44b2bac02f2df3259812ecae0088ca2d13152682';

/// Decodes every max pull test's force samples, so it is only watched by
/// the page, never by Home.
///
/// Copied from [pullOrderStat].
@ProviderFor(pullOrderStat)
final pullOrderStatProvider =
    AutoDisposeFutureProvider<PullOrderStat?>.internal(
  pullOrderStat,
  name: r'pullOrderStatProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pullOrderStatHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PullOrderStatRef = AutoDisposeFutureProviderRef<PullOrderStat?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
