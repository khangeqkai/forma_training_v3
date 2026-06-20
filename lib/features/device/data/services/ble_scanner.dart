import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';

class BleScanner {
  final StreamController<List<BleDeviceModel>> _scanController =
      StreamController.broadcast();
  Timer? _scanTimer;
  StreamSubscription<List<ScanResult>>? _scanResultsSub;
  bool _isScanning = false;

  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  }) async* {
    try {
      if (_isScanning) {
        yield* _scanController.stream;
        return;
      }

      _isScanning = true;
      final discoveredDevices = <String, BleDeviceModel>{};

      // Emit empty list initially to clear previous results
      if (!_scanController.isClosed) {
        _scanController.add([]);
      }

      // Listen to scan results - onScanResults clears results between scans.
      // Cancel any prior subscription first so only one listener is ever active
      // (this class is a keepAlive singleton; an unstored listener would leak
      // one per scan-start for the app's lifetime).
      await _scanResultsSub?.cancel();
      _scanResultsSub = FlutterBluePlus.onScanResults.listen((results) {
        // Clear previous cache and rebuild from current scan results only
        discoveredDevices.clear();
        final filteredDevices = <BleDeviceModel>[];

        for (final result in results) {
          final device = result.device;
          final deviceName = device.platformName.isNotEmpty
              ? device.platformName
              : 'Unknown Device';

          // Filter for Forma devices that are currently advertising
          if (deviceName.startsWith(BleConstants.formaDevicePrefix)) {
            final deviceId = device.remoteId.toString();
            final deviceModel = BleDeviceModel(
              id: deviceId,
              name: deviceName,
              platformName: device.platformName,
              rssi: result.rssi,
              isConnectable: result.advertisementData.connectable,
              isConnected: device.isConnected,
              serviceUuids: result.advertisementData.serviceUuids
                  .map((uuid) => uuid.toString())
                  .toList(),
              lastSeen: DateTime.now(),
              manufacturerData: result.advertisementData.manufacturerData.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            );

            // Store only currently advertising devices
            discoveredDevices[deviceId] = deviceModel;
            filteredDevices.add(deviceModel);
          }
        }

        // Always emit current results (including empty list if no devices found)
        if (!_scanController.isClosed && _isScanning) {
          final deviceList = discoveredDevices.values.toList();
          _scanController.add(deviceList);
        }
      });

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: timeout ?? BleConstants.scanTimeout,
        withServices: serviceUuids?.map((uuid) => Guid(uuid)).toList() ?? [],
        continuousUpdates: true, // Required for removeIfGone
        removeIfGone:
            const Duration(seconds: 3), // Clear devices not seen in 3 seconds
      );

      // Set up timeout
      _scanTimer = Timer(timeout ?? BleConstants.scanTimeout, () {
        stopScan();
      });

      yield* _scanController.stream;
    } catch (e) {
      _isScanning = false;
      await _scanResultsSub?.cancel();
      _scanResultsSub = null;
      throw DeviceFailure('Failed to scan for devices: $e', 'scan_error');
    }
  }

  Future<void> stopScan() async {
    try {
      if (_isScanning) {
        _isScanning = false; // Set this first to stop new events

        await FlutterBluePlus.stopScan();
        _scanTimer?.cancel();
        _scanTimer = null;
      }
    } catch (e) {
      _isScanning = false; // Ensure state is correct even if stop fails
    } finally {
      // Always tear down the scan-results listener (idempotent). This is the
      // path the scan-timeout timer always hits, so it cleans up every scan.
      await _scanResultsSub?.cancel();
      _scanResultsSub = null;
    }
  }

  void dispose() {
    // Stop scanning first to prevent new events
    _isScanning = false;
    _scanTimer?.cancel();
    _scanResultsSub?.cancel();
    _scanResultsSub = null;

    // Close scan controller if not already closed
    if (!_scanController.isClosed) {
      _scanController.close();
    }
  }
}
