// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temporal_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$temporalDataHash() => r'9681b18a520f6f97bffd35e6c23e072511cd41e9';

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

/// See also [temporalData].
@ProviderFor(temporalData)
const temporalDataProvider = TemporalDataFamily();

/// See also [temporalData].
class TemporalDataFamily extends Family<AsyncValue<List<TemporalForceData>>> {
  /// See also [temporalData].
  const TemporalDataFamily();

  /// See also [temporalData].
  TemporalDataProvider call(
    Uint8List temporalDataBlob,
  ) {
    return TemporalDataProvider(
      temporalDataBlob,
    );
  }

  @override
  TemporalDataProvider getProviderOverride(
    covariant TemporalDataProvider provider,
  ) {
    return call(
      provider.temporalDataBlob,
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
  String? get name => r'temporalDataProvider';
}

/// See also [temporalData].
class TemporalDataProvider
    extends AutoDisposeFutureProvider<List<TemporalForceData>> {
  /// See also [temporalData].
  TemporalDataProvider(
    Uint8List temporalDataBlob,
  ) : this._internal(
          (ref) => temporalData(
            ref as TemporalDataRef,
            temporalDataBlob,
          ),
          from: temporalDataProvider,
          name: r'temporalDataProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$temporalDataHash,
          dependencies: TemporalDataFamily._dependencies,
          allTransitiveDependencies:
              TemporalDataFamily._allTransitiveDependencies,
          temporalDataBlob: temporalDataBlob,
        );

  TemporalDataProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.temporalDataBlob,
  }) : super.internal();

  final Uint8List temporalDataBlob;

  @override
  Override overrideWith(
    FutureOr<List<TemporalForceData>> Function(TemporalDataRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TemporalDataProvider._internal(
        (ref) => create(ref as TemporalDataRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        temporalDataBlob: temporalDataBlob,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<TemporalForceData>> createElement() {
    return _TemporalDataProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TemporalDataProvider &&
        other.temporalDataBlob == temporalDataBlob;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, temporalDataBlob.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TemporalDataRef on AutoDisposeFutureProviderRef<List<TemporalForceData>> {
  /// The parameter `temporalDataBlob` of this provider.
  Uint8List get temporalDataBlob;
}

class _TemporalDataProviderElement
    extends AutoDisposeFutureProviderElement<List<TemporalForceData>>
    with TemporalDataRef {
  _TemporalDataProviderElement(super.provider);

  @override
  Uint8List get temporalDataBlob =>
      (origin as TemporalDataProvider).temporalDataBlob;
}

String _$temporalDataSummaryHash() =>
    r'b95d655bc5bce6583a144a99efa3ad5fcd132884';

/// See also [temporalDataSummary].
@ProviderFor(temporalDataSummary)
const temporalDataSummaryProvider = TemporalDataSummaryFamily();

/// See also [temporalDataSummary].
class TemporalDataSummaryFamily
    extends Family<AsyncValue<TemporalDataSummary>> {
  /// See also [temporalDataSummary].
  const TemporalDataSummaryFamily();

  /// See also [temporalDataSummary].
  TemporalDataSummaryProvider call(
    Uint8List temporalDataBlob,
    DateTime sessionStart,
  ) {
    return TemporalDataSummaryProvider(
      temporalDataBlob,
      sessionStart,
    );
  }

  @override
  TemporalDataSummaryProvider getProviderOverride(
    covariant TemporalDataSummaryProvider provider,
  ) {
    return call(
      provider.temporalDataBlob,
      provider.sessionStart,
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
  String? get name => r'temporalDataSummaryProvider';
}

/// See also [temporalDataSummary].
class TemporalDataSummaryProvider
    extends AutoDisposeFutureProvider<TemporalDataSummary> {
  /// See also [temporalDataSummary].
  TemporalDataSummaryProvider(
    Uint8List temporalDataBlob,
    DateTime sessionStart,
  ) : this._internal(
          (ref) => temporalDataSummary(
            ref as TemporalDataSummaryRef,
            temporalDataBlob,
            sessionStart,
          ),
          from: temporalDataSummaryProvider,
          name: r'temporalDataSummaryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$temporalDataSummaryHash,
          dependencies: TemporalDataSummaryFamily._dependencies,
          allTransitiveDependencies:
              TemporalDataSummaryFamily._allTransitiveDependencies,
          temporalDataBlob: temporalDataBlob,
          sessionStart: sessionStart,
        );

  TemporalDataSummaryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.temporalDataBlob,
    required this.sessionStart,
  }) : super.internal();

  final Uint8List temporalDataBlob;
  final DateTime sessionStart;

  @override
  Override overrideWith(
    FutureOr<TemporalDataSummary> Function(TemporalDataSummaryRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TemporalDataSummaryProvider._internal(
        (ref) => create(ref as TemporalDataSummaryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        temporalDataBlob: temporalDataBlob,
        sessionStart: sessionStart,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<TemporalDataSummary> createElement() {
    return _TemporalDataSummaryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TemporalDataSummaryProvider &&
        other.temporalDataBlob == temporalDataBlob &&
        other.sessionStart == sessionStart;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, temporalDataBlob.hashCode);
    hash = _SystemHash.combine(hash, sessionStart.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TemporalDataSummaryRef
    on AutoDisposeFutureProviderRef<TemporalDataSummary> {
  /// The parameter `temporalDataBlob` of this provider.
  Uint8List get temporalDataBlob;

  /// The parameter `sessionStart` of this provider.
  DateTime get sessionStart;
}

class _TemporalDataSummaryProviderElement
    extends AutoDisposeFutureProviderElement<TemporalDataSummary>
    with TemporalDataSummaryRef {
  _TemporalDataSummaryProviderElement(super.provider);

  @override
  Uint8List get temporalDataBlob =>
      (origin as TemporalDataSummaryProvider).temporalDataBlob;
  @override
  DateTime get sessionStart =>
      (origin as TemporalDataSummaryProvider).sessionStart;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
