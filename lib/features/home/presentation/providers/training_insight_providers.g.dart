// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_insight_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$watchSessionPerformancesUseCaseHash() =>
    r'0ff4f1f935f374337bd265b52522772c213ffb1b';

/// See also [watchSessionPerformancesUseCase].
@ProviderFor(watchSessionPerformancesUseCase)
final watchSessionPerformancesUseCaseProvider =
    AutoDisposeProvider<WatchSessionPerformancesUseCase>.internal(
  watchSessionPerformancesUseCase,
  name: r'watchSessionPerformancesUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$watchSessionPerformancesUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WatchSessionPerformancesUseCaseRef
    = AutoDisposeProviderRef<WatchSessionPerformancesUseCase>;
String _$recentSessionPerformancesHash() =>
    r'e7d8b094d9f8fc12bbe1a673ced66364bb9ce73e';

/// What the user's recent training sessions achieved. Updates when a
/// session is saved, edited or deleted.
///
/// Copied from [recentSessionPerformances].
@ProviderFor(recentSessionPerformances)
final recentSessionPerformancesProvider =
    AutoDisposeStreamProvider<List<SessionPerformanceEntity>>.internal(
  recentSessionPerformances,
  name: r'recentSessionPerformancesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recentSessionPerformancesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecentSessionPerformancesRef
    = AutoDisposeStreamProviderRef<List<SessionPerformanceEntity>>;
String _$trainingLoadHash() => r'f3feb27eb36cea1292de1233e70dbe445d62360f';

/// Time under load for the Home "Last 7 days" card.
///
/// Copied from [trainingLoad].
@ProviderFor(trainingLoad)
final trainingLoadProvider =
    AutoDisposeFutureProvider<TrainingLoadEntity>.internal(
  trainingLoad,
  name: r'trainingLoadProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$trainingLoadHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingLoadRef = AutoDisposeFutureProviderRef<TrainingLoadEntity>;
String _$effortSignalHash() => r'0c2745bdef4bd6d091bc0fc4a103abaef49db263';

/// The workout whose last runs felt and went the same way, if any.
///
/// Copied from [effortSignal].
@ProviderFor(effortSignal)
final effortSignalProvider =
    AutoDisposeFutureProvider<EffortSignalEntity?>.internal(
  effortSignal,
  name: r'effortSignalProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$effortSignalHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef EffortSignalRef = AutoDisposeFutureProviderRef<EffortSignalEntity?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
