import '../../../../../core/services/logger_service.dart';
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
    LoggerService.info('BleDeviceConnectionManager: Attempting to connect to device ${device.name} (${device.id})');
    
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
          LoggerService.error('BleDeviceConnectionManager: Connection failed - ${failure.message} (Code: ${failure.code})');
          onError(failure.message);
        },
        (_) {
          LoggerService.info('BleDeviceConnectionManager: Successfully connected to ${device.name}');
          onSuccess(device);
        },
      );
    } catch (error) {
      LoggerService.error('BleDeviceConnectionManager: Unexpected connection error - $error');
      onError(error.toString());
    }
  }

  Future<void> disconnectDevice({
    required BleDeviceEntity device,
    required Function(DeviceConnectionState) updateState,
    required Function(String) onError,
    required Function(BleDeviceEntity) onSuccess,
  }) async {
    LoggerService.info('BleDeviceConnectionManager: Disconnecting device ${device.name} (${device.id})');
    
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
          LoggerService.error('BleDeviceConnectionManager: Disconnection failed - ${failure.message} (Code: ${failure.code})');
          onError(failure.message);
        },
        (_) {
          LoggerService.info('BleDeviceConnectionManager: Successfully disconnected ${device.name}');
          onSuccess(device);
        },
      );
      
    } catch (error) {
      LoggerService.error('BleDeviceConnectionManager: Unexpected disconnection error - $error');
      onError(error.toString());
    }
  }

  Future<List<BleDeviceEntity>> getConnectedDevices() async {
    LoggerService.info('BleDeviceConnectionManager: Getting connected devices');
    
    try {
      final connectUsecase = _ref.read(connectToDeviceUsecaseProvider);
      
      final result = await connectUsecase.getConnectedDevices();
      
      return result.fold(
        (failure) {
          LoggerService.error('BleDeviceConnectionManager: Failed to get connected devices - ${failure.message}');
          return <BleDeviceEntity>[];
        },
        (devices) {
          LoggerService.info('BleDeviceConnectionManager: Found ${devices.length} connected devices');
          return devices;
        },
      );
      
    } catch (error) {
      LoggerService.error('BleDeviceConnectionManager: Error getting connected devices - $error');
      return <BleDeviceEntity>[];
    }
  }
}