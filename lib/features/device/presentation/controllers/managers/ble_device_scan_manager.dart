import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../providers/device_providers.dart';
import '../../../core/ble_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BleDeviceScanManager {
  final Ref _ref;
  StreamSubscription? _scanSubscription;

  /// Ends the scan after its timeout; cancelled when the scan stops first,
  /// so it can't end a later scan.
  Timer? _scanTimeout;

  BleDeviceScanManager(this._ref);

  Future<void> startScan({
    Duration? timeout,
    required Function(List<BleDeviceEntity>) onDevicesFound,
    required Function(Object) onError,
    required Function() onScanComplete,
  }) async {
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
          // The scan ended by itself: its timeout must not end it again
          _scanTimeout?.cancel();
          _scanTimeout = null;
          onScanComplete();
        },
      );

      // Set timeout for scan completion. In a browser the "scan" is the
      // browser's device picker, which stays open until the user chooses or
      // dismisses it; the stream closes itself then, so no timeout applies.
      _scanTimeout?.cancel();
      if (!kIsWeb) {
        _scanTimeout = Timer(timeout ?? BleConstants.scanTimeout, () async {
          _scanTimeout = null;
          if (_scanSubscription == null) return;
          try {
            await stopScan();
            onScanComplete();
          } catch (error) {
            onError(error);
          }
        });
      }
    } catch (error) {
      onError(error);
    }
  }

  Future<void> stopScan() async {
    _scanTimeout?.cancel();
    _scanTimeout = null;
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
    _scanTimeout?.cancel();
    _scanTimeout = null;
    _scanSubscription?.cancel();
    _scanSubscription = null;
  }
}
