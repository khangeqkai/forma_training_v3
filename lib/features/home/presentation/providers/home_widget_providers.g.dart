// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_widget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$homeWidgetOrderServiceHash() =>
    r'8bb5ed2b7244a87f28c41caa2e1c039e07d96589';

/// Provides the home widget order service
///
/// Copied from [homeWidgetOrderService].
@ProviderFor(homeWidgetOrderService)
final homeWidgetOrderServiceProvider =
    AutoDisposeProvider<HomeWidgetOrderService>.internal(
  homeWidgetOrderService,
  name: r'homeWidgetOrderServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$homeWidgetOrderServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HomeWidgetOrderServiceRef
    = AutoDisposeProviderRef<HomeWidgetOrderService>;
String _$homeWidgetRepositoryHash() =>
    r'df411996fd2da9eabc717ec5b346e7dcd65e061f';

/// Provides the home widget repository
///
/// Copied from [homeWidgetRepository].
@ProviderFor(homeWidgetRepository)
final homeWidgetRepositoryProvider =
    AutoDisposeProvider<HomeWidgetRepository>.internal(
  homeWidgetRepository,
  name: r'homeWidgetRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$homeWidgetRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HomeWidgetRepositoryRef = AutoDisposeProviderRef<HomeWidgetRepository>;
String _$homeWidgetsHash() => r'bcf63bd811d9babd82e927fa8a8093444ee8b960';

/// Async provider for home widgets - auto-loads and watches for changes
///
/// Copied from [homeWidgets].
@ProviderFor(homeWidgets)
final homeWidgetsProvider =
    AutoDisposeFutureProvider<List<HomeWidgetEntity>>.internal(
  homeWidgets,
  name: r'homeWidgetsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$homeWidgetsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HomeWidgetsRef = AutoDisposeFutureProviderRef<List<HomeWidgetEntity>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
