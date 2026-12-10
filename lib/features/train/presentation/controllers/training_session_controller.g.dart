// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$trainingSessionControllerHash() =>
    r'a80f9edc688d68e05e26bd5640912eb2974e0028';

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

abstract class _$TrainingSessionController
    extends BuildlessAutoDisposeNotifier<TrainingSessionStateEntity> {
  late final String profileId;

  TrainingSessionStateEntity build(
    String profileId,
  );
}

/// See also [TrainingSessionController].
@ProviderFor(TrainingSessionController)
const trainingSessionControllerProvider = TrainingSessionControllerFamily();

/// See also [TrainingSessionController].
class TrainingSessionControllerFamily
    extends Family<TrainingSessionStateEntity> {
  /// See also [TrainingSessionController].
  const TrainingSessionControllerFamily();

  /// See also [TrainingSessionController].
  TrainingSessionControllerProvider call(
    String profileId,
  ) {
    return TrainingSessionControllerProvider(
      profileId,
    );
  }

  @override
  TrainingSessionControllerProvider getProviderOverride(
    covariant TrainingSessionControllerProvider provider,
  ) {
    return call(
      provider.profileId,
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
  String? get name => r'trainingSessionControllerProvider';
}

/// See also [TrainingSessionController].
class TrainingSessionControllerProvider extends AutoDisposeNotifierProviderImpl<
    TrainingSessionController, TrainingSessionStateEntity> {
  /// See also [TrainingSessionController].
  TrainingSessionControllerProvider(
    String profileId,
  ) : this._internal(
          () => TrainingSessionController()..profileId = profileId,
          from: trainingSessionControllerProvider,
          name: r'trainingSessionControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trainingSessionControllerHash,
          dependencies: TrainingSessionControllerFamily._dependencies,
          allTransitiveDependencies:
              TrainingSessionControllerFamily._allTransitiveDependencies,
          profileId: profileId,
        );

  TrainingSessionControllerProvider._internal(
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
  TrainingSessionStateEntity runNotifierBuild(
    covariant TrainingSessionController notifier,
  ) {
    return notifier.build(
      profileId,
    );
  }

  @override
  Override overrideWith(TrainingSessionController Function() create) {
    return ProviderOverride(
      origin: this,
      override: TrainingSessionControllerProvider._internal(
        () => create()..profileId = profileId,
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
  AutoDisposeNotifierProviderElement<TrainingSessionController,
      TrainingSessionStateEntity> createElement() {
    return _TrainingSessionControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrainingSessionControllerProvider &&
        other.profileId == profileId;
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
mixin TrainingSessionControllerRef
    on AutoDisposeNotifierProviderRef<TrainingSessionStateEntity> {
  /// The parameter `profileId` of this provider.
  String get profileId;
}

class _TrainingSessionControllerProviderElement
    extends AutoDisposeNotifierProviderElement<TrainingSessionController,
        TrainingSessionStateEntity> with TrainingSessionControllerRef {
  _TrainingSessionControllerProviderElement(super.provider);

  @override
  String get profileId =>
      (origin as TrainingSessionControllerProvider).profileId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
