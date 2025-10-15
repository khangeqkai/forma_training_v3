// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_insights_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$trainingInsightsHash() => r'fb49fa57195ea9b0479f9690d5c341f4e0a04861';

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

/// Provider to calculate comprehensive training insights for a session
///
/// Copied from [trainingInsights].
@ProviderFor(trainingInsights)
const trainingInsightsProvider = TrainingInsightsFamily();

/// Provider to calculate comprehensive training insights for a session
///
/// Copied from [trainingInsights].
class TrainingInsightsFamily
    extends Family<AsyncValue<TrainingInsightsEntity?>> {
  /// Provider to calculate comprehensive training insights for a session
  ///
  /// Copied from [trainingInsights].
  const TrainingInsightsFamily();

  /// Provider to calculate comprehensive training insights for a session
  ///
  /// Copied from [trainingInsights].
  TrainingInsightsProvider call(
    String sessionId,
  ) {
    return TrainingInsightsProvider(
      sessionId,
    );
  }

  @override
  TrainingInsightsProvider getProviderOverride(
    covariant TrainingInsightsProvider provider,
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
  String? get name => r'trainingInsightsProvider';
}

/// Provider to calculate comprehensive training insights for a session
///
/// Copied from [trainingInsights].
class TrainingInsightsProvider
    extends AutoDisposeFutureProvider<TrainingInsightsEntity?> {
  /// Provider to calculate comprehensive training insights for a session
  ///
  /// Copied from [trainingInsights].
  TrainingInsightsProvider(
    String sessionId,
  ) : this._internal(
          (ref) => trainingInsights(
            ref as TrainingInsightsRef,
            sessionId,
          ),
          from: trainingInsightsProvider,
          name: r'trainingInsightsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingInsightsHash,
          dependencies: TrainingInsightsFamily._dependencies,
          allTransitiveDependencies:
              TrainingInsightsFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  TrainingInsightsProvider._internal(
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
    FutureOr<TrainingInsightsEntity?> Function(TrainingInsightsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrainingInsightsProvider._internal(
        (ref) => create(ref as TrainingInsightsRef),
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
  AutoDisposeFutureProviderElement<TrainingInsightsEntity?> createElement() {
    return _TrainingInsightsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingInsightsProvider && other.sessionId == sessionId;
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
mixin TrainingInsightsRef
    on AutoDisposeFutureProviderRef<TrainingInsightsEntity?> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _TrainingInsightsProviderElement
    extends AutoDisposeFutureProviderElement<TrainingInsightsEntity?>
    with TrainingInsightsRef {
  _TrainingInsightsProviderElement(super.provider);

  @override
  String get sessionId => (origin as TrainingInsightsProvider).sessionId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
