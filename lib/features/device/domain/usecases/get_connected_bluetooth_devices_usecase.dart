import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/device_repository.dart';

class GetConnectedBluetoothDevicesUseCase {
  final DeviceRepository repository;

  GetConnectedBluetoothDevicesUseCase(this.repository);

  /// Get currently connected BluetoothDevice objects
  /// This is specifically for OTA operations that need the actual BluetoothDevice
  Future<Either<Failure, List<BluetoothDevice>>> call() async {
    try {
      // Get connected devices from FlutterBluePlus
      final connectedDevices = FlutterBluePlus.connectedDevices;
      return Right(connectedDevices);
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to get connected Bluetooth devices: $e',
        'get_connected_devices_failed',
      ));
    }
  }

  /// Get a specific BluetoothDevice by matching device ID
  Future<Either<Failure, BluetoothDevice?>> getDeviceById(String deviceId) async {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      
      // Find device by matching platform name with device ID
      for (final device in connectedDevices) {
        if (device.platformName == deviceId || device.remoteId.str == deviceId) {
          return Right(device);
        }
      }
      
      return const Right(null); // Device not found
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to find Bluetooth device: $e',
        'find_bluetooth_device_failed',
      ));
    }
  }
}