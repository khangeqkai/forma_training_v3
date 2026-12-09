// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session_save_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$trainingSessionSaveControllerHash() =>
    r'65b63c082a3961f3293646ca15b02e31fc89d56e';

/// Orchestrates persisting / discarding a completed structured training
/// session. Gathers Riverpod-backed device max-pull statistics, then delegates
/// all business logic and database access to the use case / data layer.
///
/// The in-flight guard, snackbars and navigation stay in the page (presentation
/// concerns); this controller only performs the data work and returns the
/// outcome.
///
/// Copied from [TrainingSessionSaveController].
@ProviderFor(TrainingSessionSaveController)
final trainingSessionSaveControllerProvider =
    AutoDisposeNotifierProvider<TrainingSessionSaveController, void>.internal(
  TrainingSessionSaveController.new,
  name: r'trainingSessionSaveControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingSessionSaveControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TrainingSessionSaveController = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
