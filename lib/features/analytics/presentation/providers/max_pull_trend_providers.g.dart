// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_trend_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$maxPullTrendLocalDataSourceHash() =>
    r'4206505851ff72c61da05f0693e0462901655955';

/// See also [maxPullTrendLocalDataSource].
@ProviderFor(maxPullTrendLocalDataSource)
final maxPullTrendLocalDataSourceProvider =
    AutoDisposeProvider<MaxPullTrendLocalDataSource>.internal(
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
    = AutoDisposeProviderRef<MaxPullTrendLocalDataSource>;
String _$maxPullSessionMetricsHash() =>
    r'83b732b0fc8db7c57b1aa4dc34bd7b1f037086c0';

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

/// One test's strength numbers, worked out from its force samples. Kept
/// for the app's lifetime: a saved test's samples never change, so each is
/// decoded once.
///
/// Copied from [maxPullSessionMetrics].
@ProviderFor(maxPullSessionMetrics)
const maxPullSessionMetricsProvider = MaxPullSessionMetricsFamily();

/// One test's strength numbers, worked out from its force samples. Kept
/// for the app's lifetime: a saved test's samples never change, so each is
/// decoded once.
///
/// Copied from [maxPullSessionMetrics].
class MaxPullSessionMetricsFamily
    extends Family<AsyncValue<MaxPullSessionMetrics>> {
  /// One test's strength numbers, worked out from its force samples. Kept
  /// for the app's lifetime: a saved test's samples never change, so each is
  /// decoded once.
  ///
  /// Copied from [maxPullSessionMetrics].
  const MaxPullSessionMetricsFamily();

  /// One test's strength numbers, worked out from its force samples. Kept
  /// for the app's lifetime: a saved test's samples never change, so each is
  /// decoded once.
  ///
  /// Copied from [maxPullSessionMetrics].
  MaxPullSessionMetricsProvider call(
    String sessionId,
  ) {
    return MaxPullSessionMetricsProvider(
      sessionId,
    );
  }

  @override
  MaxPullSessionMetricsProvider getProviderOverride(
    covariant MaxPullSessionMetricsProvider provider,
  ) {
    return call(
      provider.sessionId,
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
  String? get name => r'maxPullSessionMetricsProvider';
}

/// One test's strength numbers, worked out from its force samples. Kept
/// for the app's lifetime: a saved test's samples never change, so each is
/// decoded once.
///
/// Copied from [maxPullSessionMetrics].
class MaxPullSessionMetricsProvider
    extends FutureProvider<MaxPullSessionMetrics> {
  /// One test's strength numbers, worked out from its force samples. Kept
  /// for the app's lifetime: a saved test's samples never change, so each is
  /// decoded once.
  ///
  /// Copied from [maxPullSessionMetrics].
  MaxPullSessionMetricsProvider(
    String sessionId,
  ) : this._internal(
          (ref) => maxPullSessionMetrics(
            ref as MaxPullSessionMetricsRef,
            sessionId,
          ),
          from: maxPullSessionMetricsProvider,
          name: r'maxPullSessionMetricsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$maxPullSessionMetricsHash,
          dependencies: MaxPullSessionMetricsFamily._dependencies,
          allTransitiveDependencies:
              MaxPullSessionMetricsFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  MaxPullSessionMetricsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.sessionId,
  }) : super.internal();

  final String sessionId;

  @override
  Override overrideWith(
    FutureOr<MaxPullSessionMetrics> Function(MaxPullSessionMetricsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MaxPullSessionMetricsProvider._internal(
        (ref) => create(ref as MaxPullSessionMetricsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        sessionId: sessionId,
      ),
    );
  }

  @override
  FutureProviderElement<MaxPullSessionMetrics> createElement() {
    return _MaxPullSessionMetricsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MaxPullSessionMetricsProvider &&
        other.sessionId == sessionId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, sessionId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MaxPullSessionMetricsRef on FutureProviderRef<MaxPullSessionMetrics> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _MaxPullSessionMetricsProviderElement
    extends FutureProviderElement<MaxPullSessionMetrics>
    with MaxPullSessionMetricsRef {
  _MaxPullSessionMetricsProviderElement(super.provider);

  @override
  String get sessionId => (origin as MaxPullSessionMetricsProvider).sessionId;
}

String _$maxPullTrendHash() => r'dff3e93778ecd4573150be9bce8288ea3d7fe134';

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when the user has no tests on any device.
///
/// Copied from [maxPullTrend].
@ProviderFor(maxPullTrend)
const maxPullTrendProvider = MaxPullTrendFamily();

/// Recent tests on [deviceId] (or on the device of the latest test when
/// null). Null when the user has no tests on any device.
///
/// Copied from [maxPullTrend].
class MaxPullTrendFamily extends Family<AsyncValue<MaxPullTrendEntity?>> {
  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when the user has no tests on any device.
  ///
  /// Copied from [maxPullTrend].
  const MaxPullTrendFamily();

  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when the user has no tests on any device.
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
/// null). Null when the user has no tests on any device.
///
/// Copied from [maxPullTrend].
class MaxPullTrendProvider
    extends AutoDisposeFutureProvider<MaxPullTrendEntity?> {
  /// Recent tests on [deviceId] (or on the device of the latest test when
  /// null). Null when the user has no tests on any device.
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
    FutureOr<MaxPullTrendEntity?> Function(MaxPullTrendRef provider) create,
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
  AutoDisposeFutureProviderElement<MaxPullTrendEntity?> createElement() {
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
mixin MaxPullTrendRef on AutoDisposeFutureProviderRef<MaxPullTrendEntity?> {
  /// The parameter `deviceId` of this provider.
  String? get deviceId;
}

class _MaxPullTrendProviderElement
    extends AutoDisposeFutureProviderElement<MaxPullTrendEntity?>
    with MaxPullTrendRef {
  _MaxPullTrendProviderElement(super.provider);

  @override
  String? get deviceId => (origin as MaxPullTrendProvider).deviceId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
