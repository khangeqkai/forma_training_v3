import '../entities/ble_device_entity.dart';

/// Use case for filtering and sorting discovered BLE devices
/// This encapsulates the business logic for device processing
class FilterAndSortDevicesUsecase {
  /// Filter discovered devices to show only Forma devices,
  /// sorted by signal strength (strongest first)
  List<BleDeviceEntity> call(List<BleDeviceEntity> discoveredDevices) {
    return discoveredDevices
        .where((device) => device.isFormaDevice) // Use domain logic
        .toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi)); // Sort by signal strength
  }

  /// Get the best device (strongest signal) from filtered devices
  BleDeviceEntity? getBestDevice(List<BleDeviceEntity> discoveredDevices) {
    final filteredDevices = call(discoveredDevices);
    return filteredDevices.isNotEmpty ? filteredDevices.first : null;
  }
}