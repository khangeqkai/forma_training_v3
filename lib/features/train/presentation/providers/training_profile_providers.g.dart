// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$supabaseClientHash() => r'834a58d6ae4b94e36f4e04a10d8a7684b929310e';

/// Provides the Supabase client instance
///
/// Copied from [supabaseClient].
@ProviderFor(supabaseClient)
final supabaseClientProvider = AutoDisposeProvider<SupabaseClient>.internal(
  supabaseClient,
  name: r'supabaseClientProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$supabaseClientHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SupabaseClientRef = AutoDisposeProviderRef<SupabaseClient>;
String _$trainingProfileLocalDataSourceHash() =>
    r'aeca21f9b62cef1d786ed5a7b72fde1a7f74937e';

/// Provides the local data source for training profiles
///
/// Copied from [trainingProfileLocalDataSource].
@ProviderFor(trainingProfileLocalDataSource)
final trainingProfileLocalDataSourceProvider =
    AutoDisposeProvider<TrainingProfileLocalDataSource>.internal(
  trainingProfileLocalDataSource,
  name: r'trainingProfileLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingProfileLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingProfileLocalDataSourceRef
    = AutoDisposeProviderRef<TrainingProfileLocalDataSource>;
String _$trainingProfileRemoteDataSourceHash() =>
    r'ea17e8a89c76a0ee712de39be302a0b029538a43';

/// Provides the remote data source for training profiles
///
/// Copied from [trainingProfileRemoteDataSource].
@ProviderFor(trainingProfileRemoteDataSource)
final trainingProfileRemoteDataSourceProvider =
    AutoDisposeProvider<TrainingProfileRemoteDataSource>.internal(
  trainingProfileRemoteDataSource,
  name: r'trainingProfileRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingProfileRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingProfileRemoteDataSourceRef
    = AutoDisposeProviderRef<TrainingProfileRemoteDataSource>;
String _$trainingProfileRepositoryHash() =>
    r'5a32df2981ba4c256fc5a7660024a43377f99107';

/// Provides the training profile repository
///
/// Copied from [trainingProfileRepository].
@ProviderFor(trainingProfileRepository)
final trainingProfileRepositoryProvider =
    AutoDisposeProvider<TrainingProfileRepository>.internal(
  trainingProfileRepository,
  name: r'trainingProfileRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingProfileRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingProfileRepositoryRef
    = AutoDisposeProviderRef<TrainingProfileRepository>;
String _$trainingProfileByIdHash() =>
    r'3cbdbb1f0856660cfe3eb8142233542a22c65591';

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

/// Fetch training profile by ID
///
/// Copied from [trainingProfileById].
@ProviderFor(trainingProfileById)
const trainingProfileByIdProvider = TrainingProfileByIdFamily();

/// Fetch training profile by ID
///
/// Copied from [trainingProfileById].
class TrainingProfileByIdFamily
    extends Family<AsyncValue<TrainingProfileEntity?>> {
  /// Fetch training profile by ID
  ///
  /// Copied from [trainingProfileById].
  const TrainingProfileByIdFamily();

  /// Fetch training profile by ID
  ///
  /// Copied from [trainingProfileById].
  TrainingProfileByIdProvider call({
    required String profileId,
  }) {
    return TrainingProfileByIdProvider(
      profileId: profileId,
    );
  }

  @override
  TrainingProfileByIdProvider getProviderOverride(
    covariant TrainingProfileByIdProvider provider,
  ) {
    return call(
      profileId: provider.profileId,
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
  String? get name => r'trainingProfileByIdProvider';
}

/// Fetch training profile by ID
///
/// Copied from [trainingProfileById].
class TrainingProfileByIdProvider
    extends AutoDisposeFutureProvider<TrainingProfileEntity?> {
  /// Fetch training profile by ID
  ///
  /// Copied from [trainingProfileById].
  TrainingProfileByIdProvider({
    required String profileId,
  }) : this._internal(
          (ref) => trainingProfileById(
            ref as TrainingProfileByIdRef,
            profileId: profileId,
          ),
          from: trainingProfileByIdProvider,
          name: r'trainingProfileByIdProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingProfileByIdHash,
          dependencies: TrainingProfileByIdFamily._dependencies,
          allTransitiveDependencies:
              TrainingProfileByIdFamily._allTransitiveDependencies,
          profileId: profileId,
        );

  TrainingProfileByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.profileId,
  }) : super.internal();

  final String profileId;

  @override
  Override overrideWith(
    FutureOr<TrainingProfileEntity?> Function(TrainingProfileByIdRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrainingProfileByIdProvider._internal(
        (ref) => create(ref as TrainingProfileByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        profileId: profileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<TrainingProfileEntity?> createElement() {
    return _TrainingProfileByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingProfileByIdProvider && other.profileId == profileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, profileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TrainingProfileByIdRef
    on AutoDisposeFutureProviderRef<TrainingProfileEntity?> {
  /// The parameter `profileId` of this provider.
  String get profileId;
}

class _TrainingProfileByIdProviderElement
    extends AutoDisposeFutureProviderElement<TrainingProfileEntity?>
    with TrainingProfileByIdRef {
  _TrainingProfileByIdProviderElement(super.provider);

  @override
  String get profileId => (origin as TrainingProfileByIdProvider).profileId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
