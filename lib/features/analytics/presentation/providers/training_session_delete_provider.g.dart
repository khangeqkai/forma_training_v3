// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session_delete_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$deleteTrainingSessionHash() =>
    r'90013924410dd69121d9967adc211e36424e61c4';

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

/// Provider to delete a training session and its associated breakdown records
///
/// Copied from [deleteTrainingSession].
@ProviderFor(deleteTrainingSession)
const deleteTrainingSessionProvider = DeleteTrainingSessionFamily();

/// Provider to delete a training session and its associated breakdown records
///
/// Copied from [deleteTrainingSession].
class DeleteTrainingSessionFamily
    extends Family<AsyncValue<Either<Failure, void>>> {
  /// Provider to delete a training session and its associated breakdown records
  ///
  /// Copied from [deleteTrainingSession].
  const DeleteTrainingSessionFamily();

  /// Provider to delete a training session and its associated breakdown records
  ///
  /// Copied from [deleteTrainingSession].
  DeleteTrainingSessionProvider call(
    String sessionId,
  ) {
    return DeleteTrainingSessionProvider(
      sessionId,
    );
  }

  @override
  DeleteTrainingSessionProvider getProviderOverride(
    covariant DeleteTrainingSessionProvider provider,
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
  String? get name => r'deleteTrainingSessionProvider';
}

/// Provider to delete a training session and its associated breakdown records
///
/// Copied from [deleteTrainingSession].
class DeleteTrainingSessionProvider
    extends AutoDisposeFutureProvider<Either<Failure, void>> {
  /// Provider to delete a training session and its associated breakdown records
  ///
  /// Copied from [deleteTrainingSession].
  DeleteTrainingSessionProvider(
    String sessionId,
  ) : this._internal(
          (ref) => deleteTrainingSession(
            ref as DeleteTrainingSessionRef,
            sessionId,
          ),
          from: deleteTrainingSessionProvider,
          name: r'deleteTrainingSessionProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$deleteTrainingSessionHash,
          dependencies: DeleteTrainingSessionFamily._dependencies,
          allTransitiveDependencies:
              DeleteTrainingSessionFamily._allTransitiveDependencies,
          sessionId: sessionId,
        );

  DeleteTrainingSessionProvider._internal(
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
    FutureOr<Either<Failure, void>> Function(DeleteTrainingSessionRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DeleteTrainingSessionProvider._internal(
        (ref) => create(ref as DeleteTrainingSessionRef),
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
  AutoDisposeFutureProviderElement<Either<Failure, void>> createElement() {
    return _DeleteTrainingSessionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteTrainingSessionProvider &&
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
mixin DeleteTrainingSessionRef
    on AutoDisposeFutureProviderRef<Either<Failure, void>> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;
}

class _DeleteTrainingSessionProviderElement
    extends AutoDisposeFutureProviderElement<Either<Failure, void>>
    with DeleteTrainingSessionRef {
  _DeleteTrainingSessionProviderElement(super.provider);

  @override
  String get sessionId => (origin as DeleteTrainingSessionProvider).sessionId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
