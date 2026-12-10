// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pull_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$detectedPullsHash() => r'8b4a66604f6a0c97308dd96d0d4ad92c29251776';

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

/// Provider that detects and returns all pulls from a session's temporal data
/// Uses the temporal data blob hash as the key for caching
/// Note: This provider returns base pulls without window-dependent calculations.
/// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
///
/// Copied from [detectedPulls].
@ProviderFor(detectedPulls)
const detectedPullsProvider = DetectedPullsFamily();

/// Provider that detects and returns all pulls from a session's temporal data
/// Uses the temporal data blob hash as the key for caching
/// Note: This provider returns base pulls without window-dependent calculations.
/// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
///
/// Copied from [detectedPulls].
class DetectedPullsFamily extends Family<AsyncValue<List<PullEntity>>> {
  /// Provider that detects and returns all pulls from a session's temporal data
  /// Uses the temporal data blob hash as the key for caching
  /// Note: This provider returns base pulls without window-dependent calculations.
  /// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
  ///
  /// Copied from [detectedPulls].
  const DetectedPullsFamily();

  /// Provider that detects and returns all pulls from a session's temporal data
  /// Uses the temporal data blob hash as the key for caching
  /// Note: This provider returns base pulls without window-dependent calculations.
  /// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
  ///
  /// Copied from [detectedPulls].
  DetectedPullsProvider call(
    String sessionId,
  ) {
    return DetectedPullsProvider(
      sessionId,
    );
  }

  @override
  DetectedPullsProvider getProviderOverride(
    covariant DetectedPullsProvider provider,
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
  String? get name => r'detectedPullsProvider';
}

/// Provider that detects and returns all pulls from a session's temporal data
/// Uses the temporal data blob hash as the key for caching
/// Note: This provider returns base pulls without window-dependent calculations.
/// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
///
/// Copied from [detectedPulls].
class DetectedPullsProvider
    extends AutoDisposeFutureProvider<List<PullEntity>> {
  /// Provider that detects and returns all pulls from a session's temporal data
  /// Uses the temporal data blob hash as the key for caching
  /// Note: This provider returns base pulls without window-dependent calculations.
  /// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
  ///
  /// Copied from [detectedPulls].
  DetectedPullsProvider(
    String sessionId,
  ) : this._internal(
          (ref) => detectedPulls(
            ref as DetectedPullsRef,
            sessionId,
          ),
          from: detectedPullsProvider,
          name: r'detectedPullsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$detectedPullsHash,
          dependencies: DetectedPullsFamily._dependencies,
          allTransitiveDependencies:
              DetectedPullsFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  DetectedPullsProvider._internal(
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
    FutureOr<List<PullEntity>> Function(DetectedPullsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DetectedPullsProvider._internal(
        (ref) => create(ref as DetectedPullsRef),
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
  AutoDisposeFutureProviderElement<List<PullEntity>> createElement() {
    return _DetectedPullsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DetectedPullsProvider && other.sessionId == sessionId;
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
mixin DetectedPullsRef on AutoDisposeFutureProviderRef<List<PullEntity>> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _DetectedPullsProviderElement
    extends AutoDisposeFutureProviderElement<List<PullEntity>>
    with DetectedPullsRef {
  _DetectedPullsProviderElement(super.provider);

  @override
  String get sessionId => (origin as DetectedPullsProvider).sessionId;
}

String _$pullsSummaryHash() => r'c8cf7bff564020c6ea8079de02c7c4099df713f7';

/// Provider for the current pull summary statistics
///
/// Copied from [pullsSummary].
@ProviderFor(pullsSummary)
const pullsSummaryProvider = PullsSummaryFamily();

/// Provider for the current pull summary statistics
///
/// Copied from [pullsSummary].
class PullsSummaryFamily extends Family<Map<String, dynamic>> {
  /// Provider for the current pull summary statistics
  ///
  /// Copied from [pullsSummary].
  const PullsSummaryFamily();

  /// Provider for the current pull summary statistics
  ///
  /// Copied from [pullsSummary].
  PullsSummaryProvider call(
    List<PullEntity> pulls,
  ) {
    return PullsSummaryProvider(
      pulls,
    );
  }

  @override
  PullsSummaryProvider getProviderOverride(
    covariant PullsSummaryProvider provider,
  ) {
    return call(
      provider.pulls,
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
  String? get name => r'pullsSummaryProvider';
}

/// Provider for the current pull summary statistics
///
/// Copied from [pullsSummary].
class PullsSummaryProvider extends AutoDisposeProvider<Map<String, dynamic>> {
  /// Provider for the current pull summary statistics
  ///
  /// Copied from [pullsSummary].
  PullsSummaryProvider(
    List<PullEntity> pulls,
  ) : this._internal(
          (ref) => pullsSummary(
            ref as PullsSummaryRef,
            pulls,
          ),
          from: pullsSummaryProvider,
          name: r'pullsSummaryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$pullsSummaryHash,
          dependencies: PullsSummaryFamily._dependencies,
          allTransitiveDependencies:
              PullsSummaryFamily._allTransitiveDependencies,
          pulls: pulls,
        );

  PullsSummaryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.pulls,
  }) : super.internal();

  final List<PullEntity> pulls;

  @override
  Override overrideWith(
    Map<String, dynamic> Function(PullsSummaryRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PullsSummaryProvider._internal(
        (ref) => create(ref as PullsSummaryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        pulls: pulls,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<Map<String, dynamic>> createElement() {
    return _PullsSummaryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PullsSummaryProvider && other.pulls == pulls;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, pulls.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PullsSummaryRef on AutoDisposeProviderRef<Map<String, dynamic>> {
  /// The parameter `pulls` of this provider.
  List<PullEntity> get pulls;
}

class _PullsSummaryProviderElement
    extends AutoDisposeProviderElement<Map<String, dynamic>>
    with PullsSummaryRef {
  _PullsSummaryProviderElement(super.provider);

  @override
  List<PullEntity> get pulls => (origin as PullsSummaryProvider).pulls;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
