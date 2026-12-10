// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_target_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sessionTargetMaxesHash() =>
    r'145379adf712d6b39f0e61d525bcfb745a1e7264';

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

/// The maxes a recorded session's percent targets were taken of.
///
/// "% of max pull": the device maxes saved with the session.
/// "% of today's max pull": the session stores none, so they are worked out
/// again from the max pulls on that device earlier the same day.
/// Null in manual mode.
///
/// Copied from [sessionTargetMaxes].
@ProviderFor(sessionTargetMaxes)
const sessionTargetMaxesProvider = SessionTargetMaxesFamily();

/// The maxes a recorded session's percent targets were taken of.
///
/// "% of max pull": the device maxes saved with the session.
/// "% of today's max pull": the session stores none, so they are worked out
/// again from the max pulls on that device earlier the same day.
/// Null in manual mode.
///
/// Copied from [sessionTargetMaxes].
class SessionTargetMaxesFamily extends Family<AsyncValue<HandMaxes?>> {
  /// The maxes a recorded session's percent targets were taken of.
  ///
  /// "% of max pull": the device maxes saved with the session.
  /// "% of today's max pull": the session stores none, so they are worked out
  /// again from the max pulls on that device earlier the same day.
  /// Null in manual mode.
  ///
  /// Copied from [sessionTargetMaxes].
  const SessionTargetMaxesFamily();

  /// The maxes a recorded session's percent targets were taken of.
  ///
  /// "% of max pull": the device maxes saved with the session.
  /// "% of today's max pull": the session stores none, so they are worked out
  /// again from the max pulls on that device earlier the same day.
  /// Null in manual mode.
  ///
  /// Copied from [sessionTargetMaxes].
  SessionTargetMaxesProvider call(
    TrainingSessionAnalyticsEntity session,
  ) {
    return SessionTargetMaxesProvider(
      session,
    );
  }

  @override
  SessionTargetMaxesProvider getProviderOverride(
    covariant SessionTargetMaxesProvider provider,
  ) {
    return call(
      provider.session,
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
  String? get name => r'sessionTargetMaxesProvider';
}

/// The maxes a recorded session's percent targets were taken of.
///
/// "% of max pull": the device maxes saved with the session.
/// "% of today's max pull": the session stores none, so they are worked out
/// again from the max pulls on that device earlier the same day.
/// Null in manual mode.
///
/// Copied from [sessionTargetMaxes].
class SessionTargetMaxesProvider extends AutoDisposeFutureProvider<HandMaxes?> {
  /// The maxes a recorded session's percent targets were taken of.
  ///
  /// "% of max pull": the device maxes saved with the session.
  /// "% of today's max pull": the session stores none, so they are worked out
  /// again from the max pulls on that device earlier the same day.
  /// Null in manual mode.
  ///
  /// Copied from [sessionTargetMaxes].
  SessionTargetMaxesProvider(
    TrainingSessionAnalyticsEntity session,
  ) : this._internal(
          (ref) => sessionTargetMaxes(
            ref as SessionTargetMaxesRef,
            session,
          ),
          from: sessionTargetMaxesProvider,
          name: r'sessionTargetMaxesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$sessionTargetMaxesHash,
          dependencies: SessionTargetMaxesFamily._dependencies,
          allTransitiveDependencies:
              SessionTargetMaxesFamily._allTransitiveDependencies,
          session: session,
        );

  SessionTargetMaxesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.session,
  }) : super.internal();

  final TrainingSessionAnalyticsEntity session;

  @override
  Override overrideWith(
    FutureOr<HandMaxes?> Function(SessionTargetMaxesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SessionTargetMaxesProvider._internal(
        (ref) => create(ref as SessionTargetMaxesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        session: session,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<HandMaxes?> createElement() {
    return _SessionTargetMaxesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SessionTargetMaxesProvider && other.session == session;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, session.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SessionTargetMaxesRef on AutoDisposeFutureProviderRef<HandMaxes?> {
  /// The parameter `session` of this provider.
  TrainingSessionAnalyticsEntity get session;
}

class _SessionTargetMaxesProviderElement
    extends AutoDisposeFutureProviderElement<HandMaxes?>
    with SessionTargetMaxesRef {
  _SessionTargetMaxesProviderElement(super.provider);

  @override
  TrainingSessionAnalyticsEntity get session =>
      (origin as SessionTargetMaxesProvider).session;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
