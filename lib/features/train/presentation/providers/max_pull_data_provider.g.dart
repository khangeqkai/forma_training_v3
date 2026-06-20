// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$maxPullDataServiceHash() =>
    r'389acf757eb19feb399de26b5d8a8e2ed542d04d';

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
String _$todaysMaxPullHash() => r'5a35bf6c55a1d21b9c3d3842cdcfd74753bef4ac';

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
String _$hasMaxPullDataHash() => r'79871a1975905b10d9dac1883548b989cb7130ee';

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
String _$maxPullStatisticsByDeviceHash() =>
    r'145a0cdf92a63681f5fb962c15fc864fb26237c0';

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

/// Provider for device-specific max pull statistics (for structured training target calculations)
///
/// Copied from [maxPullStatisticsByDevice].
@ProviderFor(maxPullStatisticsByDevice)
const maxPullStatisticsByDeviceProvider = MaxPullStatisticsByDeviceFamily();

/// Provider for device-specific max pull statistics (for structured training target calculations)
///
/// Copied from [maxPullStatisticsByDevice].
class MaxPullStatisticsByDeviceFamily
    extends Family<AsyncValue<MaxPullStatistics>> {
  /// Provider for device-specific max pull statistics (for structured training target calculations)
  ///
  /// Copied from [maxPullStatisticsByDevice].
  const MaxPullStatisticsByDeviceFamily();

  /// Provider for device-specific max pull statistics (for structured training target calculations)
  ///
  /// Copied from [maxPullStatisticsByDevice].
  MaxPullStatisticsByDeviceProvider call(
    String deviceId, {
    int? lookbackDays,
  }) {
    return MaxPullStatisticsByDeviceProvider(
      deviceId,
      lookbackDays: lookbackDays,
    );
  }

  @override
  MaxPullStatisticsByDeviceProvider getProviderOverride(
    covariant MaxPullStatisticsByDeviceProvider provider,
  ) {
    return call(
      provider.deviceId,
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
  String? get name => r'maxPullStatisticsByDeviceProvider';
}

/// Provider for device-specific max pull statistics (for structured training target calculations)
///
/// Copied from [maxPullStatisticsByDevice].
class MaxPullStatisticsByDeviceProvider
    extends AutoDisposeFutureProvider<MaxPullStatistics> {
  /// Provider for device-specific max pull statistics (for structured training target calculations)
  ///
  /// Copied from [maxPullStatisticsByDevice].
  MaxPullStatisticsByDeviceProvider(
    String deviceId, {
    int? lookbackDays,
  }) : this._internal(
          (ref) => maxPullStatisticsByDevice(
            ref as MaxPullStatisticsByDeviceRef,
            deviceId,
            lookbackDays: lookbackDays,
          ),
          from: maxPullStatisticsByDeviceProvider,
          name: r'maxPullStatisticsByDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$maxPullStatisticsByDeviceHash,
          dependencies: MaxPullStatisticsByDeviceFamily._dependencies,
          allTransitiveDependencies:
              MaxPullStatisticsByDeviceFamily._allTransitiveDependencies,
          deviceId: deviceId,
          lookbackDays: lookbackDays,
        );

  MaxPullStatisticsByDeviceProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.deviceId,
    required this.lookbackDays,
  }) : super.internal();

  final String deviceId;
  final int? lookbackDays;

  @override
  Override overrideWith(
    FutureOr<MaxPullStatistics> Function(MaxPullStatisticsByDeviceRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MaxPullStatisticsByDeviceProvider._internal(
        (ref) => create(ref as MaxPullStatisticsByDeviceRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        deviceId: deviceId,
        lookbackDays: lookbackDays,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<MaxPullStatistics> createElement() {
    return _MaxPullStatisticsByDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MaxPullStatisticsByDeviceProvider &&
        other.deviceId == deviceId &&
        other.lookbackDays == lookbackDays;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, deviceId.hashCode);
    hash = _SystemHash.combine(hash, lookbackDays.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MaxPullStatisticsByDeviceRef
    on AutoDisposeFutureProviderRef<MaxPullStatistics> {
  /// The parameter `deviceId` of this provider.
  String get deviceId;

  /// The parameter `lookbackDays` of this provider.
  int? get lookbackDays;
}

class _MaxPullStatisticsByDeviceProviderElement
    extends AutoDisposeFutureProviderElement<MaxPullStatistics>
    with MaxPullStatisticsByDeviceRef {
  _MaxPullStatisticsByDeviceProviderElement(super.provider);

  @override
  String get deviceId => (origin as MaxPullStatisticsByDeviceProvider).deviceId;
  @override
  int? get lookbackDays =>
      (origin as MaxPullStatisticsByDeviceProvider).lookbackDays;
}

String _$todaysMaxPullByDeviceHash() =>
    r'21e916edf0019df7ec8a40ef09e7b60ceca6e324';

/// Provider for device-specific today's max pull
///
/// Copied from [todaysMaxPullByDevice].
@ProviderFor(todaysMaxPullByDevice)
const todaysMaxPullByDeviceProvider = TodaysMaxPullByDeviceFamily();

/// Provider for device-specific today's max pull
///
/// Copied from [todaysMaxPullByDevice].
class TodaysMaxPullByDeviceFamily extends Family<AsyncValue<double?>> {
  /// Provider for device-specific today's max pull
  ///
  /// Copied from [todaysMaxPullByDevice].
  const TodaysMaxPullByDeviceFamily();

  /// Provider for device-specific today's max pull
  ///
  /// Copied from [todaysMaxPullByDevice].
  TodaysMaxPullByDeviceProvider call(
    String deviceId,
  ) {
    return TodaysMaxPullByDeviceProvider(
      deviceId,
    );
  }

  @override
  TodaysMaxPullByDeviceProvider getProviderOverride(
    covariant TodaysMaxPullByDeviceProvider provider,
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
  String? get name => r'todaysMaxPullByDeviceProvider';
}

/// Provider for device-specific today's max pull
///
/// Copied from [todaysMaxPullByDevice].
class TodaysMaxPullByDeviceProvider extends AutoDisposeFutureProvider<double?> {
  /// Provider for device-specific today's max pull
  ///
  /// Copied from [todaysMaxPullByDevice].
  TodaysMaxPullByDeviceProvider(
    String deviceId,
  ) : this._internal(
          (ref) => todaysMaxPullByDevice(
            ref as TodaysMaxPullByDeviceRef,
            deviceId,
          ),
          from: todaysMaxPullByDeviceProvider,
          name: r'todaysMaxPullByDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$todaysMaxPullByDeviceHash,
          dependencies: TodaysMaxPullByDeviceFamily._dependencies,
          allTransitiveDependencies:
              TodaysMaxPullByDeviceFamily._allTransitiveDependencies,
          deviceId: deviceId,
        );

  TodaysMaxPullByDeviceProvider._internal(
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
    FutureOr<double?> Function(TodaysMaxPullByDeviceRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TodaysMaxPullByDeviceProvider._internal(
        (ref) => create(ref as TodaysMaxPullByDeviceRef),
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
  AutoDisposeFutureProviderElement<double?> createElement() {
    return _TodaysMaxPullByDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TodaysMaxPullByDeviceProvider && other.deviceId == deviceId;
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
mixin TodaysMaxPullByDeviceRef on AutoDisposeFutureProviderRef<double?> {
  /// The parameter `deviceId` of this provider.
  String get deviceId;
}

class _TodaysMaxPullByDeviceProviderElement
    extends AutoDisposeFutureProviderElement<double?>
    with TodaysMaxPullByDeviceRef {
  _TodaysMaxPullByDeviceProviderElement(super.provider);

  @override
  String get deviceId => (origin as TodaysMaxPullByDeviceProvider).deviceId;
}

String _$hasMaxPullDataForDeviceHash() =>
    r'19019e948b5f2ea53e53e20e7cfc17a0433a17f3';

/// Provider to check if user has max pull data for a specific device
///
/// Copied from [hasMaxPullDataForDevice].
@ProviderFor(hasMaxPullDataForDevice)
const hasMaxPullDataForDeviceProvider = HasMaxPullDataForDeviceFamily();

/// Provider to check if user has max pull data for a specific device
///
/// Copied from [hasMaxPullDataForDevice].
class HasMaxPullDataForDeviceFamily extends Family<AsyncValue<bool>> {
  /// Provider to check if user has max pull data for a specific device
  ///
  /// Copied from [hasMaxPullDataForDevice].
  const HasMaxPullDataForDeviceFamily();

  /// Provider to check if user has max pull data for a specific device
  ///
  /// Copied from [hasMaxPullDataForDevice].
  HasMaxPullDataForDeviceProvider call(
    String deviceId,
  ) {
    return HasMaxPullDataForDeviceProvider(
      deviceId,
    );
  }

  @override
  HasMaxPullDataForDeviceProvider getProviderOverride(
    covariant HasMaxPullDataForDeviceProvider provider,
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
  String? get name => r'hasMaxPullDataForDeviceProvider';
}

/// Provider to check if user has max pull data for a specific device
///
/// Copied from [hasMaxPullDataForDevice].
class HasMaxPullDataForDeviceProvider extends AutoDisposeFutureProvider<bool> {
  /// Provider to check if user has max pull data for a specific device
  ///
  /// Copied from [hasMaxPullDataForDevice].
  HasMaxPullDataForDeviceProvider(
    String deviceId,
  ) : this._internal(
          (ref) => hasMaxPullDataForDevice(
            ref as HasMaxPullDataForDeviceRef,
            deviceId,
          ),
          from: hasMaxPullDataForDeviceProvider,
          name: r'hasMaxPullDataForDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$hasMaxPullDataForDeviceHash,
          dependencies: HasMaxPullDataForDeviceFamily._dependencies,
          allTransitiveDependencies:
              HasMaxPullDataForDeviceFamily._allTransitiveDependencies,
          deviceId: deviceId,
        );

  HasMaxPullDataForDeviceProvider._internal(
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
    FutureOr<bool> Function(HasMaxPullDataForDeviceRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HasMaxPullDataForDeviceProvider._internal(
        (ref) => create(ref as HasMaxPullDataForDeviceRef),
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
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _HasMaxPullDataForDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HasMaxPullDataForDeviceProvider &&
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
mixin HasMaxPullDataForDeviceRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `deviceId` of this provider.
  String get deviceId;
}

class _HasMaxPullDataForDeviceProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with HasMaxPullDataForDeviceRef {
  _HasMaxPullDataForDeviceProviderElement(super.provider);

  @override
  String get deviceId => (origin as HasMaxPullDataForDeviceProvider).deviceId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
