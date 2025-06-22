import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ble_device_entity.dart';

abstract class DeviceRepository {
  Stream<List<BleDeviceEntity>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  });
  
  Future<Either<Failure, void>> connectToDevice(String deviceId);
  
  Future<Either<Failure, void>> disconnectDevice(String deviceId);
  
  Stream<BleDeviceEntity> watchConnectionState(String deviceId);
  
  Future<Either<Failure, bool>> isBluetoothEnabled();
  
  Future<Either<Failure, bool>> enableBluetooth();
  
  Future<Either<Failure, bool>> hasLocationPermission();
  
  Future<Either<Failure, bool>> requestLocationPermission();
  
  Future<Either<Failure, bool>> hasBluetoothPermissions();
  
  Future<Either<Failure, bool>> requestBluetoothPermissions();
  
  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices();
  
  Future<Either<Failure, void>> stopScan();
}