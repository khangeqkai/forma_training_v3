// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_test_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$maxPullTestsByDeviceHash() =>
    r'abffe8de22f261b27e16c9ea966411b042afc77d';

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

/// All of the device's max pull tests, read through the same repository call
/// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
///
/// Copied from [maxPullTestsByDevice].
@ProviderFor(maxPullTestsByDevice)
const maxPullTestsByDeviceProvider = MaxPullTestsByDeviceFamily();

/// All of the device's max pull tests, read through the same repository call
/// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
///
/// Copied from [maxPullTestsByDevice].
class MaxPullTestsByDeviceFamily
    extends Family<AsyncValue<List<MaxPullTestEntity>>> {
  /// All of the device's max pull tests, read through the same repository call
  /// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
  ///
  /// Copied from [maxPullTestsByDevice].
  const MaxPullTestsByDeviceFamily();

  /// All of the device's max pull tests, read through the same repository call
  /// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
  ///
  /// Copied from [maxPullTestsByDevice].
  MaxPullTestsByDeviceProvider call(
    String deviceId,
  ) {
    return MaxPullTestsByDeviceProvider(
      deviceId,
    );
  }

  @override
  MaxPullTestsByDeviceProvider getProviderOverride(
    covariant MaxPullTestsByDeviceProvider provider,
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
  String? get name => r'maxPullTestsByDeviceProvider';
}

/// All of the device's max pull tests, read through the same repository call
/// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
///
/// Copied from [maxPullTestsByDevice].
class MaxPullTestsByDeviceProvider
    extends AutoDisposeFutureProvider<List<MaxPullTestEntity>> {
  /// All of the device's max pull tests, read through the same repository call
  /// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
  ///
  /// Copied from [maxPullTestsByDevice].
  MaxPullTestsByDeviceProvider(
    String deviceId,
  ) : this._internal(
          (ref) => maxPullTestsByDevice(
            ref as MaxPullTestsByDeviceRef,
            deviceId,
          ),
          from: maxPullTestsByDeviceProvider,
          name: r'maxPullTestsByDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$maxPullTestsByDeviceHash,
          dependencies: MaxPullTestsByDeviceFamily._dependencies,
          allTransitiveDependencies:
              MaxPullTestsByDeviceFamily._allTransitiveDependencies,
          deviceId: deviceId,
        );

  MaxPullTestsByDeviceProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.deviceId,
  }) : super.internal();

  final String deviceId;

  @override
  Override overrideWith(
    FutureOr<List<MaxPullTestEntity>> Function(MaxPullTestsByDeviceRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MaxPullTestsByDeviceProvider._internal(
        (ref) => create(ref as MaxPullTestsByDeviceRef),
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
  AutoDisposeFutureProviderElement<List<MaxPullTestEntity>> createElement() {
    return _MaxPullTestsByDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MaxPullTestsByDeviceProvider && other.deviceId == deviceId;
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
mixin MaxPullTestsByDeviceRef
    on AutoDisposeFutureProviderRef<List<MaxPullTestEntity>> {
  /// The parameter `deviceId` of this provider.
  String get deviceId;
}

class _MaxPullTestsByDeviceProviderElement
    extends AutoDisposeFutureProviderElement<List<MaxPullTestEntity>>
    with MaxPullTestsByDeviceRef {
  _MaxPullTestsByDeviceProviderElement(super.provider);

  @override
  String get deviceId => (origin as MaxPullTestsByDeviceProvider).deviceId;
}

String _$watchMaxPullTestsByDeviceHash() =>
    r'7f6f15c3b20b092c92f640912cf4e736010c1556';

/// The device's max pull tests from the local database, newest first,
/// updated whenever one is saved, edited or deleted.
///
/// Copied from [watchMaxPullTestsByDevice].
@ProviderFor(watchMaxPullTestsByDevice)
const watchMaxPullTestsByDeviceProvider = WatchMaxPullTestsByDeviceFamily();

/// The device's max pull tests from the local database, newest first,
/// updated whenever one is saved, edited or deleted.
///
/// Copied from [watchMaxPullTestsByDevice].
class WatchMaxPullTestsByDeviceFamily
    extends Family<AsyncValue<List<MaxPullTestEntity>>> {
  /// The device's max pull tests from the local database, newest first,
  /// updated whenever one is saved, edited or deleted.
  ///
  /// Copied from [watchMaxPullTestsByDevice].
  const WatchMaxPullTestsByDeviceFamily();

  /// The device's max pull tests from the local database, newest first,
  /// updated whenever one is saved, edited or deleted.
  ///
  /// Copied from [watchMaxPullTestsByDevice].
  WatchMaxPullTestsByDeviceProvider call(
    String deviceId,
  ) {
    return WatchMaxPullTestsByDeviceProvider(
      deviceId,
    );
  }

  @override
  WatchMaxPullTestsByDeviceProvider getProviderOverride(
    covariant WatchMaxPullTestsByDeviceProvider provider,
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
  String? get name => r'watchMaxPullTestsByDeviceProvider';
}

/// The device's max pull tests from the local database, newest first,
/// updated whenever one is saved, edited or deleted.
///
/// Copied from [watchMaxPullTestsByDevice].
class WatchMaxPullTestsByDeviceProvider
    extends AutoDisposeStreamProvider<List<MaxPullTestEntity>> {
  /// The device's max pull tests from the local database, newest first,
  /// updated whenever one is saved, edited or deleted.
  ///
  /// Copied from [watchMaxPullTestsByDevice].
  WatchMaxPullTestsByDeviceProvider(
    String deviceId,
  ) : this._internal(
          (ref) => watchMaxPullTestsByDevice(
            ref as WatchMaxPullTestsByDeviceRef,
            deviceId,
          ),
          from: watchMaxPullTestsByDeviceProvider,
          name: r'watchMaxPullTestsByDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$watchMaxPullTestsByDeviceHash,
          dependencies: WatchMaxPullTestsByDeviceFamily._dependencies,
          allTransitiveDependencies:
              WatchMaxPullTestsByDeviceFamily._allTransitiveDependencies,
          deviceId: deviceId,
        );

  WatchMaxPullTestsByDeviceProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.deviceId,
  }) : super.internal();

  final String deviceId;

  @override
  Override overrideWith(
    Stream<List<MaxPullTestEntity>> Function(
            WatchMaxPullTestsByDeviceRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WatchMaxPullTestsByDeviceProvider._internal(
        (ref) => create(ref as WatchMaxPullTestsByDeviceRef),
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
  AutoDisposeStreamProviderElement<List<MaxPullTestEntity>> createElement() {
    return _WatchMaxPullTestsByDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WatchMaxPullTestsByDeviceProvider &&
        other.deviceId == deviceId;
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
mixin WatchMaxPullTestsByDeviceRef
    on AutoDisposeStreamProviderRef<List<MaxPullTestEntity>> {
  /// The parameter `deviceId` of this provider.
  String get deviceId;
}

class _WatchMaxPullTestsByDeviceProviderElement
    extends AutoDisposeStreamProviderElement<List<MaxPullTestEntity>>
    with WatchMaxPullTestsByDeviceRef {
  _WatchMaxPullTestsByDeviceProviderElement(super.provider);

  @override
  String get deviceId => (origin as WatchMaxPullTestsByDeviceProvider).deviceId;
}

String _$maxPullFreshnessServiceHash() =>
    r'3896db05bca50d2b41c670403e9324a4605033b3';

/// See also [maxPullFreshnessService].
@ProviderFor(maxPullFreshnessService)
final maxPullFreshnessServiceProvider =
    AutoDisposeProvider<MaxPullFreshnessService>.internal(
  maxPullFreshnessService,
  name: r'maxPullFreshnessServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$maxPullFreshnessServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MaxPullFreshnessServiceRef
    = AutoDisposeProviderRef<MaxPullFreshnessService>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
