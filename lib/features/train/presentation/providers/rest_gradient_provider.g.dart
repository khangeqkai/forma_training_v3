// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rest_gradient_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$restGradientNotifierHash() =>
    r'3108509a97ff0d5ad66920fcf6e8540fffbf5c96';

/// Provider that tracks whether the rest gradient should be shown
/// Used to change the app background when showing rest between sets
///
/// Copied from [RestGradientNotifier].
@ProviderFor(RestGradientNotifier)
final restGradientNotifierProvider =
    AutoDisposeNotifierProvider<RestGradientNotifier, bool>.internal(
  RestGradientNotifier.new,
  name: r'restGradientNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$restGradientNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RestGradientNotifier = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
