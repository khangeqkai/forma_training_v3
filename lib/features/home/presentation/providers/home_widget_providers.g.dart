// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_widget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$homeWidgetOrderServiceHash() =>
    r'045cd91986dcbd8c0b7d7305827271dc79195042';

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
    r'9442cc57573b2c19ca2e94ee98ef9e69e43650af';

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
String _$homeWidgetsHash() => r'3e4a611919ccc4fbd8aa5967c93c41a90dfa2141';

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
