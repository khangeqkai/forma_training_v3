import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/ble_remote_datasource.dart';
import '../../data/repositories/device_repository_impl.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/usecases/scan_for_devices_usecase.dart';
import '../../domain/usecases/connect_to_device_usecase.dart';
import '../../domain/usecases/disconnect_device_usecase.dart';
import '../../domain/usecases/get_connection_status_usecase.dart';
import '../../domain/usecases/get_connected_bluetooth_devices_usecase.dart';

part 'device_providers.g.dart';

@Riverpod(keepAlive: true)
BleRemoteDataSource bleRemoteDataSource(Ref ref) {
  final dataSource = BleRemoteDataSourceImpl();
  
  // Set up disposal to prevent resource leaks
  ref.onDispose(() {
    dataSource.dispose();
  });
  
  return dataSource;
}

@Riverpod(keepAlive: true)
DeviceRepository deviceRepository(Ref ref) {
  return DeviceRepositoryImpl(
    remoteDataSource: ref.read(bleRemoteDataSourceProvider),
  );
}

@riverpod
ScanForDevicesUsecase scanForDevicesUsecase(Ref ref) {
  return ScanForDevicesUsecase(ref.read(deviceRepositoryProvider));
}

@riverpod
ConnectToDeviceUsecase connectToDeviceUsecase(Ref ref) {
  return ConnectToDeviceUsecase(ref.read(deviceRepositoryProvider));
}

@riverpod
DisconnectDeviceUsecase disconnectDeviceUsecase(Ref ref) {
  return DisconnectDeviceUsecase(ref.read(deviceRepositoryProvider));
}

@riverpod
GetConnectionStatusUsecase getConnectionStatusUsecase(Ref ref) {
  return GetConnectionStatusUsecase(ref.read(deviceRepositoryProvider));
}

@riverpod
GetConnectedBluetoothDevicesUseCase getConnectedBluetoothDevicesUseCase(Ref ref) {
  return GetConnectedBluetoothDevicesUseCase(ref.read(deviceRepositoryProvider));
}