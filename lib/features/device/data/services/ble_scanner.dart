import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../datasources/web_bluetooth/web_bluetooth_bridge.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';
import '../../core/web_bluetooth_failure_codes.dart';
import '../../domain/services/ota_ble_service.dart';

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
    if (kIsWeb) {
      yield* _selectDeviceWithBrowserPicker();
      return;
    }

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

  /// Browser "scan": Web Bluetooth cannot scan in the background. The browser
  /// shows its own device picker and hands back the one device the user
  /// chose, so the stream yields exactly one single-device list and closes.
  ///
  /// The picker is user-paced, so no scan timeout applies. Must be reached
  /// from a user gesture (tap) or the browser rejects the request.
  Stream<List<BleDeviceModel>> _selectDeviceWithBrowserPicker() async* {
    if (!WebBluetoothBridge.isApiAvailable) {
      throw webBluetoothUnsupportedFailure();
    }

    final picked = Completer<List<ScanResult>>();
    StreamSubscription<List<ScanResult>>? resultsSub;

    try {
      WebBluetoothBridge.installDisconnectHook(_handleBrowserDisconnect);

      resultsSub = FlutterBluePlus.onScanResults.listen(
        (results) {
          if (results.isNotEmpty && !picked.isCompleted) {
            picked.complete(results);
          }
        },
        onError: (Object error) {
          if (!picked.isCompleted) picked.completeError(error);
        },
      );

      // The picker only lists devices advertising the Forma service. Every
      // other service the app reads must be declared up front or the browser
      // blocks access to it after connecting.
      await FlutterBluePlus.startScan(
        withServices: [Guid(BleConstants.customServiceUuid)],
        webOptionalServices: [
          Guid(BleConstants.batteryServiceUuid),
          Guid(BleConstants.deviceInformationServiceUuid),
          Guid(OtaBleService.otaServiceUuid),
        ],
      );

      final result = (await picked.future).first;
      final device = result.device;
      final deviceName = device.platformName;

      if (!deviceName.startsWith(BleConstants.formaDevicePrefix)) {
        throw DeviceFailure(
          'The selected device "$deviceName" is not a Forma device. '
          'Choose a device whose name starts with '
          '${BleConstants.formaDevicePrefix}.',
          WebBluetoothFailureCodes.notFormaDevice,
        );
      }

      yield [
        BleDeviceModel(
          id: device.remoteId.toString(),
          name: deviceName,
          platformName: deviceName,
          rssi: result.rssi,
          isConnectable: true,
          isConnected: device.isConnected,
          serviceUuids: const [],
          lastSeen: DateTime.now(),
        ),
      ];
    } on DeviceFailure {
      rethrow;
    } catch (e) {
      throw _browserPickerFailure(e);
    } finally {
      await resultsSub?.cancel();
      await FlutterBluePlus.stopScan();
    }
  }

  DeviceFailure _browserPickerFailure(Object error) {
    final description = error is FlutterBluePlusException
        ? (error.description ?? error.toString())
        : error.toString();
    final lowered = description.toLowerCase();

    // Chrome reports a dismissed picker as NotFoundError; Bluefy reports a
    // cancellation message.
    if (lowered.contains('notfounderror') || lowered.contains('cancel')) {
      return const DeviceFailure(
        'No device was selected. Make sure your Forma device is on and '
        'nearby, then scan again and pick it from the browser list.',
        WebBluetoothFailureCodes.deviceNotSelected,
      );
    }

    // Bluefy answers with a bare "2" when the iPhone's Bluetooth is not
    // accepting connections, so the raw description alone tells users nothing.
    return DeviceFailure(
      'The browser could not open the Bluetooth device list '
      '(browser error: $description). Make sure Bluetooth is on. On iPhone, '
      'open Settings > Bluetooth and turn on "Allow New Connections".',
      WebBluetoothFailureCodes.requestFailed,
    );
  }

  /// The browser reported that a picked device dropped its connection.
  /// flutter_blue_plus only learns about it when told to disconnect, which
  /// is what publishes the disconnected state to the rest of the app.
  void _handleBrowserDisconnect(String deviceId) {
    final device = BluetoothDevice.fromId(deviceId);
    if (device.isConnected) {
      unawaited(device.disconnect(queue: false));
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
