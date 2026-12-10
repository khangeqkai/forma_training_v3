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
String _$getEffortSignalUseCaseHash() =>
    r'f1b3b7f7f87652172c4fd21988fa904450fd7d52';

/// What the user's recent training sessions achieved. Updates when a
/// session is saved, edited or deleted.
///
/// Copied from [getEffortSignalUseCase].
@ProviderFor(getEffortSignalUseCase)
final getEffortSignalUseCaseProvider =
    AutoDisposeProvider<GetEffortSignalUseCase>.internal(
  getEffortSignalUseCase,
  name: r'getEffortSignalUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getEffortSignalUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetEffortSignalUseCaseRef
    = AutoDisposeProviderRef<GetEffortSignalUseCase>;
String _$recentSessionPerformancesHash() =>
    r'826cd0dad07dfb121ae21c76d6e0c87d47e2456d';

/// See also [recentSessionPerformances].
@ProviderFor(recentSessionPerformances)
final recentSessionPerformancesProvider =
    AutoDisposeStreamProvider<RecentPerformancesEntity>.internal(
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
    = AutoDisposeStreamProviderRef<RecentPerformancesEntity>;
String _$unreadableRecentSessionsHash() =>
    r'3268745542f2ef338ebaeed35e2b6096904bf3a7';

/// Recent sessions left out of the Home cards because they can't be read.
///
/// Copied from [unreadableRecentSessions].
@ProviderFor(unreadableRecentSessions)
final unreadableRecentSessionsProvider =
    AutoDisposeFutureProvider<int>.internal(
  unreadableRecentSessions,
  name: r'unreadableRecentSessionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$unreadableRecentSessionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UnreadableRecentSessionsRef = AutoDisposeFutureProviderRef<int>;
String _$trainingLoadHash() => r'4f52f95190f01a6ecec499a36934823963b2d801';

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
String _$effortSignalHash() => r'f95b7537e75991d98b49ce51922d2990bda0ecc3';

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
