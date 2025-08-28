// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ota_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$firmwareRemoteDataSourceHash() =>
    r'a7dc22f39c51de466192570f2e7d7f4ec73ed852';

/// See also [firmwareRemoteDataSource].
@ProviderFor(firmwareRemoteDataSource)
final firmwareRemoteDataSourceProvider =
    Provider<FirmwareRemoteDataSource>.internal(
  firmwareRemoteDataSource,
  name: r'firmwareRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$firmwareRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FirmwareRemoteDataSourceRef = ProviderRef<FirmwareRemoteDataSource>;
String _$otaBleDataSourceHash() => r'b197b573aedc56503d1336563d243e072422570f';

/// See also [otaBleDataSource].
@ProviderFor(otaBleDataSource)
final otaBleDataSourceProvider = Provider<OtaBleDataSource>.internal(
  otaBleDataSource,
  name: r'otaBleDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$otaBleDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OtaBleDataSourceRef = ProviderRef<OtaBleDataSource>;
String _$firmwareRepositoryHash() =>
    r'2f113b6f9ea533bc7cacc6fb80fb9bd4aea7170c';

/// See also [firmwareRepository].
@ProviderFor(firmwareRepository)
final firmwareRepositoryProvider = Provider<FirmwareRepository>.internal(
  firmwareRepository,
  name: r'firmwareRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$firmwareRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FirmwareRepositoryRef = ProviderRef<FirmwareRepository>;
String _$checkFirmwareUpdatesUseCaseHash() =>
    r'fa5da085df930f915129bc5468fb985adb0f3d90';

/// See also [checkFirmwareUpdatesUseCase].
@ProviderFor(checkFirmwareUpdatesUseCase)
final checkFirmwareUpdatesUseCaseProvider =
    AutoDisposeProvider<CheckFirmwareUpdatesUseCase>.internal(
  checkFirmwareUpdatesUseCase,
  name: r'checkFirmwareUpdatesUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$checkFirmwareUpdatesUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CheckFirmwareUpdatesUseCaseRef
    = AutoDisposeProviderRef<CheckFirmwareUpdatesUseCase>;
String _$downloadFirmwareUseCaseHash() =>
    r'2734c6e05d0844083167c6beee3420971186735d';

/// See also [downloadFirmwareUseCase].
@ProviderFor(downloadFirmwareUseCase)
final downloadFirmwareUseCaseProvider =
    AutoDisposeProvider<DownloadFirmwareUseCase>.internal(
  downloadFirmwareUseCase,
  name: r'downloadFirmwareUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$downloadFirmwareUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DownloadFirmwareUseCaseRef
    = AutoDisposeProviderRef<DownloadFirmwareUseCase>;
String _$startOtaUpdateUseCaseHash() =>
    r'8a3bde77da75b0ca4370bf4a8f5c3a6af9004fc4';

/// See also [startOtaUpdateUseCase].
@ProviderFor(startOtaUpdateUseCase)
final startOtaUpdateUseCaseProvider =
    AutoDisposeProvider<StartOtaUpdateUseCase>.internal(
  startOtaUpdateUseCase,
  name: r'startOtaUpdateUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$startOtaUpdateUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StartOtaUpdateUseCaseRef
    = AutoDisposeProviderRef<StartOtaUpdateUseCase>;
String _$monitorOtaProgressUseCaseHash() =>
    r'e2cdc43d459364f83a6f4987bacc50e73e38e29a';

/// See also [monitorOtaProgressUseCase].
@ProviderFor(monitorOtaProgressUseCase)
final monitorOtaProgressUseCaseProvider =
    AutoDisposeProvider<MonitorOtaProgressUseCase>.internal(
  monitorOtaProgressUseCase,
  name: r'monitorOtaProgressUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$monitorOtaProgressUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MonitorOtaProgressUseCaseRef
    = AutoDisposeProviderRef<MonitorOtaProgressUseCase>;
String _$abortOtaUpdateUseCaseHash() =>
    r'9697974c4d097d4cb2f01288cbeebd82d4190cd0';

/// See also [abortOtaUpdateUseCase].
@ProviderFor(abortOtaUpdateUseCase)
final abortOtaUpdateUseCaseProvider =
    AutoDisposeProvider<AbortOtaUpdateUseCase>.internal(
  abortOtaUpdateUseCase,
  name: r'abortOtaUpdateUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$abortOtaUpdateUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AbortOtaUpdateUseCaseRef
    = AutoDisposeProviderRef<AbortOtaUpdateUseCase>;
String _$availableFirmwareHash() => r'de5d021d2751356e7d54d9df8fc8695c44abf60e';

/// See also [availableFirmware].
@ProviderFor(availableFirmware)
final availableFirmwareProvider =
    AutoDisposeFutureProvider<List<FirmwareEntity>>.internal(
  availableFirmware,
  name: r'availableFirmwareProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$availableFirmwareHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AvailableFirmwareRef
    = AutoDisposeFutureProviderRef<List<FirmwareEntity>>;
String _$firmwareUpdatesForDeviceHash() =>
    r'8de96b2fbfc1db81106bf85f43a6a41b9ab56769';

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

/// See also [firmwareUpdatesForDevice].
@ProviderFor(firmwareUpdatesForDevice)
const firmwareUpdatesForDeviceProvider = FirmwareUpdatesForDeviceFamily();

/// See also [firmwareUpdatesForDevice].
class FirmwareUpdatesForDeviceFamily
    extends Family<AsyncValue<List<FirmwareEntity>>> {
  /// See also [firmwareUpdatesForDevice].
  const FirmwareUpdatesForDeviceFamily();

  /// See also [firmwareUpdatesForDevice].
  FirmwareUpdatesForDeviceProvider call({
    String? currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) {
    return FirmwareUpdatesForDeviceProvider(
      currentVersion: currentVersion,
      hardwareVersion: hardwareVersion,
      stableOnly: stableOnly,
    );
  }

  @override
  FirmwareUpdatesForDeviceProvider getProviderOverride(
    covariant FirmwareUpdatesForDeviceProvider provider,
  ) {
    return call(
      currentVersion: provider.currentVersion,
      hardwareVersion: provider.hardwareVersion,
      stableOnly: provider.stableOnly,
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
  String? get name => r'firmwareUpdatesForDeviceProvider';
}

/// See also [firmwareUpdatesForDevice].
class FirmwareUpdatesForDeviceProvider
    extends AutoDisposeFutureProvider<List<FirmwareEntity>> {
  /// See also [firmwareUpdatesForDevice].
  FirmwareUpdatesForDeviceProvider({
    String? currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) : this._internal(
          (ref) => firmwareUpdatesForDevice(
            ref as FirmwareUpdatesForDeviceRef,
            currentVersion: currentVersion,
            hardwareVersion: hardwareVersion,
            stableOnly: stableOnly,
          ),
          from: firmwareUpdatesForDeviceProvider,
          name: r'firmwareUpdatesForDeviceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$firmwareUpdatesForDeviceHash,
          dependencies: FirmwareUpdatesForDeviceFamily._dependencies,
          allTransitiveDependencies:
              FirmwareUpdatesForDeviceFamily._allTransitiveDependencies,
          currentVersion: currentVersion,
          hardwareVersion: hardwareVersion,
          stableOnly: stableOnly,
        );

  FirmwareUpdatesForDeviceProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.currentVersion,
    required this.hardwareVersion,
    required this.stableOnly,
  }) : super.internal();

  final String? currentVersion;
  final String? hardwareVersion;
  final bool stableOnly;

  @override
  Override overrideWith(
    FutureOr<List<FirmwareEntity>> Function(
            FirmwareUpdatesForDeviceRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FirmwareUpdatesForDeviceProvider._internal(
        (ref) => create(ref as FirmwareUpdatesForDeviceRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        currentVersion: currentVersion,
        hardwareVersion: hardwareVersion,
        stableOnly: stableOnly,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<FirmwareEntity>> createElement() {
    return _FirmwareUpdatesForDeviceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FirmwareUpdatesForDeviceProvider &&
        other.currentVersion == currentVersion &&
        other.hardwareVersion == hardwareVersion &&
        other.stableOnly == stableOnly;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, currentVersion.hashCode);
    hash = _SystemHash.combine(hash, hardwareVersion.hashCode);
    hash = _SystemHash.combine(hash, stableOnly.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FirmwareUpdatesForDeviceRef
    on AutoDisposeFutureProviderRef<List<FirmwareEntity>> {
  /// The parameter `currentVersion` of this provider.
  String? get currentVersion;

  /// The parameter `hardwareVersion` of this provider.
  String? get hardwareVersion;

  /// The parameter `stableOnly` of this provider.
  bool get stableOnly;
}

class _FirmwareUpdatesForDeviceProviderElement
    extends AutoDisposeFutureProviderElement<List<FirmwareEntity>>
    with FirmwareUpdatesForDeviceRef {
  _FirmwareUpdatesForDeviceProviderElement(super.provider);

  @override
  String? get currentVersion =>
      (origin as FirmwareUpdatesForDeviceProvider).currentVersion;
  @override
  String? get hardwareVersion =>
      (origin as FirmwareUpdatesForDeviceProvider).hardwareVersion;
  @override
  bool get stableOnly =>
      (origin as FirmwareUpdatesForDeviceProvider).stableOnly;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
