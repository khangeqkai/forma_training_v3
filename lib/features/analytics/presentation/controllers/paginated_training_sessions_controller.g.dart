// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_training_sessions_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$paginatedTrainingSessionsControllerHash() =>
    r'636ad727106f4bb11e9fc8e2b193b98639d47a1d';

/// Pages through the user's training sessions with the active filters
/// applied in the query. Reloads when the user, the filters or the first
/// sync change.
///
/// Copied from [PaginatedTrainingSessionsController].
@ProviderFor(PaginatedTrainingSessionsController)
final paginatedTrainingSessionsControllerProvider =
    AutoDisposeAsyncNotifierProvider<PaginatedTrainingSessionsController,
        TrainingSessionsListState>.internal(
  PaginatedTrainingSessionsController.new,
  name: r'paginatedTrainingSessionsControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$paginatedTrainingSessionsControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PaginatedTrainingSessionsController
    = AutoDisposeAsyncNotifier<TrainingSessionsListState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
