// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_widget_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$homeWidgetControllerHash() =>
    r'fd3767d7346feed614fac0ce14546ae9714969ef';

/// Moves and saves the order of the Home cards. Saves run one after
/// another, so a card dropped while the last order is still saving is
/// saved after it rather than refused.
///
/// Copied from [HomeWidgetController].
@ProviderFor(HomeWidgetController)
final homeWidgetControllerProvider =
    NotifierProvider<HomeWidgetController, void>.internal(
  HomeWidgetController.new,
  name: r'homeWidgetControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$homeWidgetControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$HomeWidgetController = Notifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
