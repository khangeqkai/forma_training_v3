import 'dart:async';
import 'package:flutter/foundation.dart';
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
    required Function(Object) onError,
    required Function() onScanComplete,
    required Function(DeviceConnectionState) updateState,
  }) async {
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
      _scanSubscription =
          scanUsecase.call(timeout: timeout ?? BleConstants.scanTimeout).listen(
        (devices) {
          if (devices.isNotEmpty) {
            onDevicesFound(devices);
          }
        },
        onError: (Object error) {
          onError(error);
        },
        onDone: () {
          onScanComplete();
        },
      );

      // Set timeout for scan completion. In a browser the "scan" is the
      // browser's device picker, which stays open until the user chooses or
      // dismisses it; the stream closes itself then, so no timeout applies.
      if (!kIsWeb) {
        Timer(timeout ?? BleConstants.scanTimeout, () {
          if (_scanSubscription != null) {
            stopScan();
            onScanComplete();
          }
        });
      }
    } catch (error) {
      onError(error);
    }
  }

  Future<void> stopScan() async {
    try {
      final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);
      await scanUsecase.stopScan();

      _scanSubscription?.cancel();
      _scanSubscription = null;
    } catch (error) {
      rethrow;
    }
  }

  void dispose() {
    _scanSubscription?.cancel();
    _scanSubscription = null;
  }
}
