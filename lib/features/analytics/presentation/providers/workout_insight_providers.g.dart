// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_insight_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$getWorkoutHistoryUseCaseHash() =>
    r'2b0bc79eb0f50c903b9871c6084c335bba0a7c1c';

/// See also [getWorkoutHistoryUseCase].
@ProviderFor(getWorkoutHistoryUseCase)
final getWorkoutHistoryUseCaseProvider =
    AutoDisposeProvider<GetWorkoutHistoryUseCase>.internal(
  getWorkoutHistoryUseCase,
  name: r'getWorkoutHistoryUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getWorkoutHistoryUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetWorkoutHistoryUseCaseRef
    = AutoDisposeProviderRef<GetWorkoutHistoryUseCase>;
String _$workoutHistoryHash() => r'cb1a41d94e1fe591baafdd660507171ce1268d72';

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

/// A session with the earlier runs of its workout on the same edge.
///
/// Copied from [workoutHistory].
@ProviderFor(workoutHistory)
const workoutHistoryProvider = WorkoutHistoryFamily();

/// A session with the earlier runs of its workout on the same edge.
///
/// Copied from [workoutHistory].
class WorkoutHistoryFamily extends Family<AsyncValue<WorkoutHistoryEntity>> {
  /// A session with the earlier runs of its workout on the same edge.
  ///
  /// Copied from [workoutHistory].
  const WorkoutHistoryFamily();

  /// A session with the earlier runs of its workout on the same edge.
  ///
  /// Copied from [workoutHistory].
  WorkoutHistoryProvider call(
    String sessionId,
  ) {
    return WorkoutHistoryProvider(
      sessionId,
    );
  }

  @override
  WorkoutHistoryProvider getProviderOverride(
    covariant WorkoutHistoryProvider provider,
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
  String? get name => r'workoutHistoryProvider';
}

/// A session with the earlier runs of its workout on the same edge.
///
/// Copied from [workoutHistory].
class WorkoutHistoryProvider
    extends AutoDisposeFutureProvider<WorkoutHistoryEntity> {
  /// A session with the earlier runs of its workout on the same edge.
  ///
  /// Copied from [workoutHistory].
  WorkoutHistoryProvider(
    String sessionId,
  ) : this._internal(
          (ref) => workoutHistory(
            ref as WorkoutHistoryRef,
            sessionId,
          ),
          from: workoutHistoryProvider,
          name: r'workoutHistoryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$workoutHistoryHash,
          dependencies: WorkoutHistoryFamily._dependencies,
          allTransitiveDependencies:
              WorkoutHistoryFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  WorkoutHistoryProvider._internal(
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
    FutureOr<WorkoutHistoryEntity> Function(WorkoutHistoryRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WorkoutHistoryProvider._internal(
        (ref) => create(ref as WorkoutHistoryRef),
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
  AutoDisposeFutureProviderElement<WorkoutHistoryEntity> createElement() {
    return _WorkoutHistoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkoutHistoryProvider && other.sessionId == sessionId;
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
mixin WorkoutHistoryRef on AutoDisposeFutureProviderRef<WorkoutHistoryEntity> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _WorkoutHistoryProviderElement
    extends AutoDisposeFutureProviderElement<WorkoutHistoryEntity>
    with WorkoutHistoryRef {
  _WorkoutHistoryProviderElement(super.provider);

  @override
  String get sessionId => (origin as WorkoutHistoryProvider).sessionId;
}

String _$fadeAnalysisHash() => r'e39c786ad3fc41c90c4855cb41535b14b77f5536';

/// Where the session faded and failed, and whether earlier runs did too.
///
/// Copied from [fadeAnalysis].
@ProviderFor(fadeAnalysis)
const fadeAnalysisProvider = FadeAnalysisFamily();

/// Where the session faded and failed, and whether earlier runs did too.
///
/// Copied from [fadeAnalysis].
class FadeAnalysisFamily extends Family<AsyncValue<FadeAnalysisEntity>> {
  /// Where the session faded and failed, and whether earlier runs did too.
  ///
  /// Copied from [fadeAnalysis].
  const FadeAnalysisFamily();

  /// Where the session faded and failed, and whether earlier runs did too.
  ///
  /// Copied from [fadeAnalysis].
  FadeAnalysisProvider call(
    String sessionId,
  ) {
    return FadeAnalysisProvider(
      sessionId,
    );
  }

  @override
  FadeAnalysisProvider getProviderOverride(
    covariant FadeAnalysisProvider provider,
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
  String? get name => r'fadeAnalysisProvider';
}

/// Where the session faded and failed, and whether earlier runs did too.
///
/// Copied from [fadeAnalysis].
class FadeAnalysisProvider
    extends AutoDisposeFutureProvider<FadeAnalysisEntity> {
  /// Where the session faded and failed, and whether earlier runs did too.
  ///
  /// Copied from [fadeAnalysis].
  FadeAnalysisProvider(
    String sessionId,
  ) : this._internal(
          (ref) => fadeAnalysis(
            ref as FadeAnalysisRef,
            sessionId,
          ),
          from: fadeAnalysisProvider,
          name: r'fadeAnalysisProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$fadeAnalysisHash,
          dependencies: FadeAnalysisFamily._dependencies,
          allTransitiveDependencies:
              FadeAnalysisFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  FadeAnalysisProvider._internal(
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
    FutureOr<FadeAnalysisEntity> Function(FadeAnalysisRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FadeAnalysisProvider._internal(
        (ref) => create(ref as FadeAnalysisRef),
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
  AutoDisposeFutureProviderElement<FadeAnalysisEntity> createElement() {
    return _FadeAnalysisProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FadeAnalysisProvider && other.sessionId == sessionId;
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
mixin FadeAnalysisRef on AutoDisposeFutureProviderRef<FadeAnalysisEntity> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _FadeAnalysisProviderElement
    extends AutoDisposeFutureProviderElement<FadeAnalysisEntity>
    with FadeAnalysisRef {
  _FadeAnalysisProviderElement(super.provider);

  @override
  String get sessionId => (origin as FadeAnalysisProvider).sessionId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
