// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$maxPullDataServiceHash() =>
    r'71f7d7d311888949dd5c198bc0498ae56b7e7128';

/// Provider for max pull data service
///
/// Copied from [maxPullDataService].
@ProviderFor(maxPullDataService)
final maxPullDataServiceProvider =
    AutoDisposeProvider<MaxPullDataService>.internal(
  maxPullDataService,
  name: r'maxPullDataServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$maxPullDataServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MaxPullDataServiceRef = AutoDisposeProviderRef<MaxPullDataService>;
String _$maxPullStatisticsHash() => r'506201939061aa10e4536ae8153655299aac53c0';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Provider for max pull statistics
///
/// Copied from [maxPullStatistics].
@ProviderFor(maxPullStatistics)
const maxPullStatisticsProvider = MaxPullStatisticsFamily();

/// Provider for max pull statistics
///
/// Copied from [maxPullStatistics].
class MaxPullStatisticsFamily extends Family<AsyncValue<MaxPullStatistics>> {
  /// Provider for max pull statistics
  ///
  /// Copied from [maxPullStatistics].
  const MaxPullStatisticsFamily();

  /// Provider for max pull statistics
  ///
  /// Copied from [maxPullStatistics].
  MaxPullStatisticsProvider call({
    int? lookbackDays,
  }) {
    return MaxPullStatisticsProvider(
      lookbackDays: lookbackDays,
    );
  }

  @override
  MaxPullStatisticsProvider getProviderOverride(
    covariant MaxPullStatisticsProvider provider,
  ) {
    return call(
      lookbackDays: provider.lookbackDays,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'maxPullStatisticsProvider';
}

/// Provider for max pull statistics
///
/// Copied from [maxPullStatistics].
class MaxPullStatisticsProvider
    extends AutoDisposeFutureProvider<MaxPullStatistics> {
  /// Provider for max pull statistics
  ///
  /// Copied from [maxPullStatistics].
  MaxPullStatisticsProvider({
    int? lookbackDays,
  }) : this._internal(
          (ref) => maxPullStatistics(
            ref as MaxPullStatisticsRef,
            lookbackDays: lookbackDays,
          ),
          from: maxPullStatisticsProvider,
          name: r'maxPullStatisticsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$maxPullStatisticsHash,
          dependencies: MaxPullStatisticsFamily._dependencies,
          allTransitiveDependencies:
              MaxPullStatisticsFamily._allTransitiveDependencies,
          lookbackDays: lookbackDays,
        );

  MaxPullStatisticsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.lookbackDays,
  }) : super.internal();

  final int? lookbackDays;

  @override
  Override overrideWith(
    FutureOr<MaxPullStatistics> Function(MaxPullStatisticsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MaxPullStatisticsProvider._internal(
        (ref) => create(ref as MaxPullStatisticsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        lookbackDays: lookbackDays,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<MaxPullStatistics> createElement() {
    return _MaxPullStatisticsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MaxPullStatisticsProvider &&
        other.lookbackDays == lookbackDays;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, lookbackDays.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MaxPullStatisticsRef on AutoDisposeFutureProviderRef<MaxPullStatistics> {
  /// The parameter `lookbackDays` of this provider.
  int? get lookbackDays;
}

class _MaxPullStatisticsProviderElement
    extends AutoDisposeFutureProviderElement<MaxPullStatistics>
    with MaxPullStatisticsRef {
  _MaxPullStatisticsProviderElement(super.provider);

  @override
  int? get lookbackDays => (origin as MaxPullStatisticsProvider).lookbackDays;
}

String _$todaysMaxPullHash() => r'7a969587e83a27dcf592d80a8de27a50a47c1377';

/// Provider for today's max pull specifically
///
/// Copied from [todaysMaxPull].
@ProviderFor(todaysMaxPull)
final todaysMaxPullProvider = AutoDisposeFutureProvider<double?>.internal(
  todaysMaxPull,
  name: r'todaysMaxPullProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todaysMaxPullHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TodaysMaxPullRef = AutoDisposeFutureProviderRef<double?>;
String _$hasMaxPullDataHash() => r'79d2c826f429cb5e9d6d056d5d2a8d2e64b91d00';

/// Provider to check if user has max pull data
///
/// Copied from [hasMaxPullData].
@ProviderFor(hasMaxPullData)
final hasMaxPullDataProvider = AutoDisposeFutureProvider<bool>.internal(
  hasMaxPullData,
  name: r'hasMaxPullDataProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$hasMaxPullDataHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HasMaxPullDataRef = AutoDisposeFutureProviderRef<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
