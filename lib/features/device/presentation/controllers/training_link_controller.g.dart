// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_link_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$trainingLinkControllerHash() =>
    r'be807c8984bc14641ec56e049847dc6f651e3e85';

/// Keeps the device of a running session connected.
///
/// When the device drops (or the training controller drops it because it
/// stopped sending data), the device is reconnected once automatically,
/// without the browser's device list. If that fails the status is
/// [TrainingLinkStatus.lost] and the session pages offer [reconnect]. The
/// pages resume their session when the device is back.
///
/// Copied from [TrainingLinkController].
@ProviderFor(TrainingLinkController)
final trainingLinkControllerProvider =
    NotifierProvider<TrainingLinkController, TrainingLinkState>.internal(
  TrainingLinkController.new,
  name: r'trainingLinkControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trainingLinkControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TrainingLinkController = Notifier<TrainingLinkState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
