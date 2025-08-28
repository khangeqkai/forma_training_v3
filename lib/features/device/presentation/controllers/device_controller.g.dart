// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredDevicesHash() => r'c88915cf825c09ded788ca740b3229e6503b3dd0';

/// Provider for filtered and sorted Forma devices
/// Watches device state and automatically updates when discovered devices change
///
/// Copied from [filteredDevices].
@ProviderFor(filteredDevices)
final filteredDevicesProvider =
    AutoDisposeProvider<List<BleDeviceEntity>>.internal(
  filteredDevices,
  name: r'filteredDevicesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredDevicesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredDevicesRef = AutoDisposeProviderRef<List<BleDeviceEntity>>;
String _$bestDeviceHash() => r'42025bd8e21f34050b1ec22359c9e596c8448c2e';

/// Provider for the best device (strongest signal)
/// Watches device state and automatically updates when discovered devices change
///
/// Copied from [bestDevice].
@ProviderFor(bestDevice)
final bestDeviceProvider = AutoDisposeProvider<BleDeviceEntity?>.internal(
  bestDevice,
  name: r'bestDeviceProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$bestDeviceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BestDeviceRef = AutoDisposeProviderRef<BleDeviceEntity?>;
String _$deviceControllerHash() => r'fc7cfde5526d9da4e0e68ab785d06caf8e1757a8';

/// See also [DeviceController].
@ProviderFor(DeviceController)
final deviceControllerProvider =
    NotifierProvider<DeviceController, DeviceConnectionState>.internal(
  DeviceController.new,
  name: r'deviceControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$deviceControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DeviceController = Notifier<DeviceConnectionState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
