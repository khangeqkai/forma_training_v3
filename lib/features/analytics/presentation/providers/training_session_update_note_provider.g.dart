// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session_update_note_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$updateTrainingSessionNoteHash() =>
    r'2c7a30149c853ac18e495872feae82ab674aa62f';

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

/// Provider to update training session note
///
/// Copied from [updateTrainingSessionNote].
@ProviderFor(updateTrainingSessionNote)
const updateTrainingSessionNoteProvider = UpdateTrainingSessionNoteFamily();

/// Provider to update training session note
///
/// Copied from [updateTrainingSessionNote].
class UpdateTrainingSessionNoteFamily extends Family<AsyncValue<void>> {
  /// Provider to update training session note
  ///
  /// Copied from [updateTrainingSessionNote].
  const UpdateTrainingSessionNoteFamily();

  /// Provider to update training session note
  ///
  /// Copied from [updateTrainingSessionNote].
  UpdateTrainingSessionNoteProvider call({
    required String sessionId,
    required String? note,
  }) {
    return UpdateTrainingSessionNoteProvider(
      sessionId: sessionId,
      note: note,
    );
  }

  @override
  UpdateTrainingSessionNoteProvider getProviderOverride(
    covariant UpdateTrainingSessionNoteProvider provider,
  ) {
    return call(
      sessionId: provider.sessionId,
      note: provider.note,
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
  String? get name => r'updateTrainingSessionNoteProvider';
}

/// Provider to update training session note
///
/// Copied from [updateTrainingSessionNote].
class UpdateTrainingSessionNoteProvider
    extends AutoDisposeFutureProvider<void> {
  /// Provider to update training session note
  ///
  /// Copied from [updateTrainingSessionNote].
  UpdateTrainingSessionNoteProvider({
    required String sessionId,
    required String? note,
  }) : this._internal(
          (ref) => updateTrainingSessionNote(
            ref as UpdateTrainingSessionNoteRef,
            sessionId: sessionId,
            note: note,
          ),
          from: updateTrainingSessionNoteProvider,
          name: r'updateTrainingSessionNoteProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$updateTrainingSessionNoteHash,
          dependencies: UpdateTrainingSessionNoteFamily._dependencies,
          allTransitiveDependencies:
              UpdateTrainingSessionNoteFamily._allTransitiveDependencies,
          sessionId: sessionId,
          note: note,
        );

  UpdateTrainingSessionNoteProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.sessionId,
    required this.note,
  }) : super.internal();

  final String sessionId;
  final String? note;

  @override
  Override overrideWith(
    FutureOr<void> Function(UpdateTrainingSessionNoteRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UpdateTrainingSessionNoteProvider._internal(
        (ref) => create(ref as UpdateTrainingSessionNoteRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        sessionId: sessionId,
        note: note,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<void> createElement() {
    return _UpdateTrainingSessionNoteProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UpdateTrainingSessionNoteProvider &&
        other.sessionId == sessionId &&
        other.note == note;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, sessionId.hashCode);
    hash = _SystemHash.combine(hash, note.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UpdateTrainingSessionNoteRef on AutoDisposeFutureProviderRef<void> {
  /// The parameter `sessionId` of this provider.
  String get sessionId;

  /// The parameter `note` of this provider.
  String? get note;
}

class _UpdateTrainingSessionNoteProviderElement
    extends AutoDisposeFutureProviderElement<void>
    with UpdateTrainingSessionNoteRef {
  _UpdateTrainingSessionNoteProviderElement(super.provider);

  @override
  String get sessionId =>
      (origin as UpdateTrainingSessionNoteProvider).sessionId;
  @override
  String? get note => (origin as UpdateTrainingSessionNoteProvider).note;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
