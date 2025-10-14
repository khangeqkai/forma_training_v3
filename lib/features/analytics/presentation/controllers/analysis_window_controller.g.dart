// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_window_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$analysisWindowControllerHash() =>
    r'1fc7cb30e4d4f998a7b1cdfac8739995db9191d2';

/// Controller to manage the selected analysis window duration
/// Special value -1.0 indicates "Auto" mode (adaptive window)
///
/// Copied from [AnalysisWindowController].
@ProviderFor(AnalysisWindowController)
final analysisWindowControllerProvider =
    NotifierProvider<AnalysisWindowController, double>.internal(
  AnalysisWindowController.new,
  name: r'analysisWindowControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$analysisWindowControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AnalysisWindowController = Notifier<double>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
