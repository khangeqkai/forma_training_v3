// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_trend_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$maxPullTrendLocalDataSourceHash() =>
    r'03245dda41917a1a390a9e907274eb7ff2278b72';

/// See also [maxPullTrendLocalDataSource].
@ProviderFor(maxPullTrendLocalDataSource)
final maxPullTrendLocalDataSourceProvider =
    Provider<MaxPullTrendLocalDataSource>.internal(
  maxPullTrendLocalDataSource,
  name: r'maxPullTrendLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$maxPullTrendLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MaxPullTrendLocalDataSourceRef
    = ProviderRef<MaxPullTrendLocalDataSource>;
String _$maxPullTrendRepositoryHash() =>
    r'e125771b30f14a258043bafc6415495071d4f500';

/// Kept for the app's lifetime: it holds the decoded tests.
///
/// Copied from [maxPullTrendRepository].
@ProviderFor(maxPullTrendRepository)
final maxPullTrendRepositoryProvider =
    Provider<MaxPullTrendRepository>.internal(
  maxPullTrendRepository,
  name: r'maxPullTrendRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$maxPullTrendRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MaxPullTrendRepositoryRef = ProviderRef<MaxPullTrendRepository>;
String _$watchMaxPullTrendUseCaseHash() =>
    r'fa1aa83240fb64a8662291cbd811cb7f02f7be3a';

/// See also [watchMaxPullTrendUseCase].
@ProviderFor(watchMaxPullTrendUseCase)
final watchMaxPullTrendUseCaseProvider =
    AutoDisposeProvider<WatchMaxPullTrendUseCase>.internal(
  watchMaxPullTrendUseCase,
  name: r'watchMaxPullTrendUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$watchMaxPullTrendUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WatchMaxPullTrendUseCaseRef
    = AutoDisposeProviderRef<WatchMaxPullTrendUseCase>;
String _$maxPullTrendHash() => r'a28e6449bc6b5170e2e39c8f42993839cd745da6';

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

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when there are none. Updates when a test changes.
///
/// Copied from [maxPullTrend].
@ProviderFor(maxPullTrend)
const maxPullTrendProvider = MaxPullTrendFamily();

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when there are none. Updates when a test changes.
///
/// Copied from [maxPullTrend].
class MaxPullTrendFamily extends Family<AsyncValue<MaxPullTrendEntity?>> {
  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when there are none. Updates when a test changes.
  ///
  /// Copied from [maxPullTrend].
  const MaxPullTrendFamily();

  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when there are none. Updates when a test changes.
  ///
  /// Copied from [maxPullTrend].
  MaxPullTrendProvider call(
    String? deviceId,
  ) {
    return MaxPullTrendProvider(
      deviceId,
    );
  }

  @override
  MaxPullTrendProvider getProviderOverride(
    covariant MaxPullTrendProvider provider,
  ) {
    return call(
      provider.deviceId,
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
  String? get name => r'maxPullTrendProvider';
}

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when there are none. Updates when a test changes.
///
/// Copied from [maxPullTrend].
class MaxPullTrendProvider
    extends AutoDisposeStreamProvider<MaxPullTrendEntity?> {
  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when there are none. Updates when a test changes.
  ///
  /// Copied from [maxPullTrend].
  MaxPullTrendProvider(
    String? deviceId,
  ) : this._internal(
          (ref) => maxPullTrend(
            ref as MaxPullTrendRef,
            deviceId,
          ),
          from: maxPullTrendProvider,
          name: r'maxPullTrendProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$maxPullTrendHash,
          dependencies: MaxPullTrendFamily._dependencies,
          allTransitiveDependencies:
              MaxPullTrendFamily._allTransitiveDependencies,
          deviceId: deviceId,
        );

  MaxPullTrendProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.deviceId,
  }) : super.internal();

  final String? deviceId;

  @override
  Override overrideWith(
    Stream<MaxPullTrendEntity?> Function(MaxPullTrendRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MaxPullTrendProvider._internal(
        (ref) => create(ref as MaxPullTrendRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        deviceId: deviceId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<MaxPullTrendEntity?> createElement() {
    return _MaxPullTrendProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MaxPullTrendProvider && other.deviceId == deviceId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, deviceId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MaxPullTrendRef on AutoDisposeStreamProviderRef<MaxPullTrendEntity?> {
  /// The parameter `deviceId` of this provider.
  String? get deviceId;
}

class _MaxPullTrendProviderElement
    extends AutoDisposeStreamProviderElement<MaxPullTrendEntity?>
    with MaxPullTrendRef {
  _MaxPullTrendProviderElement(super.provider);

  @override
  String? get deviceId => (origin as MaxPullTrendProvider).deviceId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
