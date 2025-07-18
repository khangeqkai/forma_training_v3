import 'dart:async';
import '../../../../../core/services/logger_service.dart';
import '../../../domain/entities/device_connection_state.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../providers/device_providers.dart';
import '../../../core/ble_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BleDeviceScanManager {
  final Ref _ref;
  StreamSubscription? _scanSubscription;
  
  BleDeviceScanManager(this._ref);

  Future<void> startScan({
    Duration? timeout,
    required Function(List<BleDeviceEntity>) onDevicesFound,
    required Function(String) onError,
    required Function() onScanComplete,
    required Function(DeviceConnectionState) updateState,
  }) async {
    LoggerService.info('BleDeviceScanManager: Starting device scan');
    
    // Update state to scanning
    updateState(DeviceConnectionState(
      isLoading: true,
      error: null,
      scanState: BleScanState.scanning,
      isScanning: true,
      discoveredDevices: [],
      lastScanTime: DateTime.now(),
    ));

    try {
      final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);
      
      // Start listening to scan results
      _scanSubscription?.cancel();
      _scanSubscription = scanUsecase.call(timeout: timeout ?? BleConstants.scanTimeout)
          .listen(
            (devices) {
              LoggerService.info('BleDeviceScanManager: Received ${devices.length} devices from scan');
              
              if (devices.isNotEmpty) {
                onDevicesFound(devices);
              }
            },
            onError: (error) {
              LoggerService.error('BleDeviceScanManager: Scan error - $error');
              onError(error.toString());
            },
            onDone: () {
              LoggerService.info('BleDeviceScanManager: Scan completed');
              onScanComplete();
            },
          );

      // Set timeout for scan completion
      Timer(timeout ?? BleConstants.scanTimeout, () {
        if (_scanSubscription != null) {
          stopScan();
          onScanComplete();
        }
      });

    } catch (error) {
      LoggerService.error('BleDeviceScanManager: Error starting scan - $error');
      onError(error.toString());
    }
  }

  Future<void> stopScan() async {
    LoggerService.info('BleDeviceScanManager: Stopping device scan');
    
    try {
      final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);
      await scanUsecase.stopScan();
      
      _scanSubscription?.cancel();
      _scanSubscription = null;
      
      LoggerService.info('BleDeviceScanManager: Scan stopped successfully');
    } catch (error) {
      LoggerService.error('BleDeviceScanManager: Error stopping scan - $error');
      rethrow;
    }
  }

  void dispose() {
    LoggerService.info('BleDeviceScanManager: Disposing scan manager');
    _scanSubscription?.cancel();
    _scanSubscription = null;
  }
}