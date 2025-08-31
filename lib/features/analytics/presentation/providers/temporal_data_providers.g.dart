// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temporal_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$temporalDataHash() => r'dff28f48b5fe4e7badbeb3e71bc7fd01312e924c';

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
    String blobHash,
  ) {
    return TemporalDataProvider(
      blobHash,
    );
  }

  @override
  TemporalDataProvider getProviderOverride(
    covariant TemporalDataProvider provider,
  ) {
    return call(
      provider.blobHash,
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
    String blobHash,
  ) : this._internal(
          (ref) => temporalData(
            ref as TemporalDataRef,
            blobHash,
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
          blobHash: blobHash,
        );

  TemporalDataProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.blobHash,
  }) : super.internal();

  final String blobHash;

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
        blobHash: blobHash,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<TemporalForceData>> createElement() {
    return _TemporalDataProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TemporalDataProvider && other.blobHash == blobHash;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, blobHash.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TemporalDataRef on AutoDisposeFutureProviderRef<List<TemporalForceData>> {
  /// The parameter `blobHash` of this provider.
  String get blobHash;
}

class _TemporalDataProviderElement
    extends AutoDisposeFutureProviderElement<List<TemporalForceData>>
    with TemporalDataRef {
  _TemporalDataProviderElement(super.provider);

  @override
  String get blobHash => (origin as TemporalDataProvider).blobHash;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
