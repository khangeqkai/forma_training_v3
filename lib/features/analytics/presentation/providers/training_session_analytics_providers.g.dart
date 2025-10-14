// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session_analytics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$trainingSessionsAnalyticsHash() =>
    r'c053b82cdf94938efda0553ac18b7a77b71aad3a';

/// Provider to fetch all training sessions for the current user
///
/// Copied from [trainingSessionsAnalytics].
@ProviderFor(trainingSessionsAnalytics)
final trainingSessionsAnalyticsProvider =
    AutoDisposeFutureProvider<List<TrainingSessionAnalyticsEntity>>.internal(
  trainingSessionsAnalytics,
  name: r'trainingSessionsAnalyticsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingSessionsAnalyticsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TrainingSessionsAnalyticsRef
    = AutoDisposeFutureProviderRef<List<TrainingSessionAnalyticsEntity>>;
String _$trainingSessionByIdHash() =>
    r'a03c31f48e38da4b23a4ebc418827e5cea91d20d';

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

/// Provider to fetch a single training session by ID
///
/// Copied from [trainingSessionById].
@ProviderFor(trainingSessionById)
const trainingSessionByIdProvider = TrainingSessionByIdFamily();

/// Provider to fetch a single training session by ID
///
/// Copied from [trainingSessionById].
class TrainingSessionByIdFamily
    extends Family<AsyncValue<TrainingSessionAnalyticsEntity?>> {
  /// Provider to fetch a single training session by ID
  ///
  /// Copied from [trainingSessionById].
  const TrainingSessionByIdFamily();

  /// Provider to fetch a single training session by ID
  ///
  /// Copied from [trainingSessionById].
  TrainingSessionByIdProvider call(
    String sessionId,
  ) {
    return TrainingSessionByIdProvider(
      sessionId,
    );
  }

  @override
  TrainingSessionByIdProvider getProviderOverride(
    covariant TrainingSessionByIdProvider provider,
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
  String? get name => r'trainingSessionByIdProvider';
}

/// Provider to fetch a single training session by ID
///
/// Copied from [trainingSessionById].
class TrainingSessionByIdProvider
    extends AutoDisposeFutureProvider<TrainingSessionAnalyticsEntity?> {
  /// Provider to fetch a single training session by ID
  ///
  /// Copied from [trainingSessionById].
  TrainingSessionByIdProvider(
    String sessionId,
  ) : this._internal(
          (ref) => trainingSessionById(
            ref as TrainingSessionByIdRef,
            sessionId,
          ),
          from: trainingSessionByIdProvider,
          name: r'trainingSessionByIdProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingSessionByIdHash,
          dependencies: TrainingSessionByIdFamily._dependencies,
          allTransitiveDependencies:
              TrainingSessionByIdFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  TrainingSessionByIdProvider._internal(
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
    FutureOr<TrainingSessionAnalyticsEntity?> Function(
            TrainingSessionByIdRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrainingSessionByIdProvider._internal(
        (ref) => create(ref as TrainingSessionByIdRef),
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
  AutoDisposeFutureProviderElement<TrainingSessionAnalyticsEntity?>
      createElement() {
    return _TrainingSessionByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingSessionByIdProvider && other.sessionId == sessionId;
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
mixin TrainingSessionByIdRef
    on AutoDisposeFutureProviderRef<TrainingSessionAnalyticsEntity?> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _TrainingSessionByIdProviderElement
    extends AutoDisposeFutureProviderElement<TrainingSessionAnalyticsEntity?>
    with TrainingSessionByIdRef {
  _TrainingSessionByIdProviderElement(super.provider);

  @override
  String get sessionId => (origin as TrainingSessionByIdProvider).sessionId;
}

String _$trainingBreakdownBySessionHash() =>
    r'f09f32fbebfc4161eed1499c74cdde51b8f3ffe6';

/// Provider to fetch breakdown records for a training session
///
/// Copied from [trainingBreakdownBySession].
@ProviderFor(trainingBreakdownBySession)
const trainingBreakdownBySessionProvider = TrainingBreakdownBySessionFamily();

/// Provider to fetch breakdown records for a training session
///
/// Copied from [trainingBreakdownBySession].
class TrainingBreakdownBySessionFamily
    extends Family<AsyncValue<List<TrainingBreakdownAnalyticsEntity>>> {
  /// Provider to fetch breakdown records for a training session
  ///
  /// Copied from [trainingBreakdownBySession].
  const TrainingBreakdownBySessionFamily();

  /// Provider to fetch breakdown records for a training session
  ///
  /// Copied from [trainingBreakdownBySession].
  TrainingBreakdownBySessionProvider call(
    String sessionId,
  ) {
    return TrainingBreakdownBySessionProvider(
      sessionId,
    );
  }

  @override
  TrainingBreakdownBySessionProvider getProviderOverride(
    covariant TrainingBreakdownBySessionProvider provider,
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
  String? get name => r'trainingBreakdownBySessionProvider';
}

/// Provider to fetch breakdown records for a training session
///
/// Copied from [trainingBreakdownBySession].
class TrainingBreakdownBySessionProvider
    extends AutoDisposeFutureProvider<List<TrainingBreakdownAnalyticsEntity>> {
  /// Provider to fetch breakdown records for a training session
  ///
  /// Copied from [trainingBreakdownBySession].
  TrainingBreakdownBySessionProvider(
    String sessionId,
  ) : this._internal(
          (ref) => trainingBreakdownBySession(
            ref as TrainingBreakdownBySessionRef,
            sessionId,
          ),
          from: trainingBreakdownBySessionProvider,
          name: r'trainingBreakdownBySessionProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingBreakdownBySessionHash,
          dependencies: TrainingBreakdownBySessionFamily._dependencies,
          allTransitiveDependencies:
              TrainingBreakdownBySessionFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  TrainingBreakdownBySessionProvider._internal(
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
    FutureOr<List<TrainingBreakdownAnalyticsEntity>> Function(
            TrainingBreakdownBySessionRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrainingBreakdownBySessionProvider._internal(
        (ref) => create(ref as TrainingBreakdownBySessionRef),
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
  AutoDisposeFutureProviderElement<List<TrainingBreakdownAnalyticsEntity>>
      createElement() {
    return _TrainingBreakdownBySessionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingBreakdownBySessionProvider &&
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
mixin TrainingBreakdownBySessionRef
    on AutoDisposeFutureProviderRef<List<TrainingBreakdownAnalyticsEntity>> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _TrainingBreakdownBySessionProviderElement
    extends AutoDisposeFutureProviderElement<
        List<TrainingBreakdownAnalyticsEntity>>
    with TrainingBreakdownBySessionRef {
  _TrainingBreakdownBySessionProviderElement(super.provider);

  @override
  String get sessionId =>
      (origin as TrainingBreakdownBySessionProvider).sessionId;
}

String _$trainingBreakdownBySetHash() =>
    r'65748f8088f459824bc8467c4425b47453c7d688';

/// Provider to fetch breakdown records for a specific set
///
/// Copied from [trainingBreakdownBySet].
@ProviderFor(trainingBreakdownBySet)
const trainingBreakdownBySetProvider = TrainingBreakdownBySetFamily();

/// Provider to fetch breakdown records for a specific set
///
/// Copied from [trainingBreakdownBySet].
class TrainingBreakdownBySetFamily
    extends Family<AsyncValue<List<TrainingBreakdownAnalyticsEntity>>> {
  /// Provider to fetch breakdown records for a specific set
  ///
  /// Copied from [trainingBreakdownBySet].
  const TrainingBreakdownBySetFamily();

  /// Provider to fetch breakdown records for a specific set
  ///
  /// Copied from [trainingBreakdownBySet].
  TrainingBreakdownBySetProvider call(
    String sessionId,
    int setIndex,
  ) {
    return TrainingBreakdownBySetProvider(
      sessionId,
      setIndex,
    );
  }

  @override
  TrainingBreakdownBySetProvider getProviderOverride(
    covariant TrainingBreakdownBySetProvider provider,
  ) {
    return call(
      provider.sessionId,
      provider.setIndex,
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
  String? get name => r'trainingBreakdownBySetProvider';
}

/// Provider to fetch breakdown records for a specific set
///
/// Copied from [trainingBreakdownBySet].
class TrainingBreakdownBySetProvider
    extends AutoDisposeFutureProvider<List<TrainingBreakdownAnalyticsEntity>> {
  /// Provider to fetch breakdown records for a specific set
  ///
  /// Copied from [trainingBreakdownBySet].
  TrainingBreakdownBySetProvider(
    String sessionId,
    int setIndex,
  ) : this._internal(
          (ref) => trainingBreakdownBySet(
            ref as TrainingBreakdownBySetRef,
            sessionId,
            setIndex,
          ),
          from: trainingBreakdownBySetProvider,
          name: r'trainingBreakdownBySetProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingBreakdownBySetHash,
          dependencies: TrainingBreakdownBySetFamily._dependencies,
          allTransitiveDependencies:
              TrainingBreakdownBySetFamily._allTransitiveDependencies,
          sessionId: sessionId,
          setIndex: setIndex,
        );

  TrainingBreakdownBySetProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.sessionId,
    required this.setIndex,
  }) : super.internal();

  final String sessionId;
  final int setIndex;

  @override
  Override overrideWith(
    FutureOr<List<TrainingBreakdownAnalyticsEntity>> Function(
            TrainingBreakdownBySetRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrainingBreakdownBySetProvider._internal(
        (ref) => create(ref as TrainingBreakdownBySetRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        sessionId: sessionId,
        setIndex: setIndex,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<TrainingBreakdownAnalyticsEntity>>
      createElement() {
    return _TrainingBreakdownBySetProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingBreakdownBySetProvider &&
        other.sessionId == sessionId &&
        other.setIndex == setIndex;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, sessionId.hashCode);
    hash = _SystemHash.combine(hash, setIndex.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TrainingBreakdownBySetRef
    on AutoDisposeFutureProviderRef<List<TrainingBreakdownAnalyticsEntity>> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;

  /// The parameter `setIndex` of this provider.
  int get setIndex;
}

class _TrainingBreakdownBySetProviderElement
    extends AutoDisposeFutureProviderElement<
        List<TrainingBreakdownAnalyticsEntity>> with TrainingBreakdownBySetRef {
  _TrainingBreakdownBySetProviderElement(super.provider);

  @override
  String get sessionId => (origin as TrainingBreakdownBySetProvider).sessionId;
  @override
  int get setIndex => (origin as TrainingBreakdownBySetProvider).setIndex;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
