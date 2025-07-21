import '../../../domain/entities/device_connection_state.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BleDeviceConnectionManager {
  final Ref _ref;
  
  BleDeviceConnectionManager(this._ref);

  Future<void> connectToDevice({
    required BleDeviceEntity device,
    required Function(DeviceConnectionState) updateState,
    required Function(String) onError,
    required Function(BleDeviceEntity) onSuccess,
  }) async {
    
    updateState(DeviceConnectionState(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.connecting,
      connectingDevice: device,
      selectedDevice: device,
      lastConnectionTime: DateTime.now(),
    ));

    try {
      final connectUsecase = _ref.read(connectToDeviceUsecaseProvider);
      
      // Start connection
      final result = await connectUsecase.call(device.id);
      
      result.fold(
        (failure) {
          onError(failure.message);
        },
        (_) {
          onSuccess(device);
        },
      );
    } catch (error) {
      onError(error.toString());
    }
  }

  Future<void> disconnectDevice({
    required BleDeviceEntity device,
    required Function(DeviceConnectionState) updateState,
    required Function(String) onError,
    required Function(BleDeviceEntity) onSuccess,
  }) async {
    
    updateState(const DeviceConnectionState(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.disconnecting,
    ));

    try {
      final disconnectUsecase = _ref.read(disconnectDeviceUsecaseProvider);
      
      final result = await disconnectUsecase.call(device.id);
      
      result.fold(
        (failure) {
          onError(failure.message);
        },
        (_) {
          onSuccess(device);
        },
      );
      
    } catch (error) {
      onError(error.toString());
    }
  }

  Future<List<BleDeviceEntity>> getConnectedDevices() async {
    
    try {
      final connectUsecase = _ref.read(connectToDeviceUsecaseProvider);
      
      final result = await connectUsecase.getConnectedDevices();
      
      return result.fold(
        (failure) {
          return <BleDeviceEntity>[];
        },
        (devices) {
          return devices;
        },
      );
      
    } catch (error) {
      return <BleDeviceEntity>[];
    }
  }
}