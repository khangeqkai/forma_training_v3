import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';

class BleScanner {
  final StreamController<List<BleDeviceModel>> _scanController = StreamController.broadcast();
  Timer? _scanTimer;
  bool _isScanning = false;

  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  }) async* {
    LoggerService.info('BleScanner: Starting device scan');
    
    try {
      if (_isScanning) {
        LoggerService.warning('BleScanner: Scan already in progress');
        yield* _scanController.stream;
        return;
      }

      _isScanning = true;
      final discoveredDevices = <String, BleDeviceModel>{};

      // Emit empty list initially
      if (!_scanController.isClosed) {
        _scanController.add([]);
        LoggerService.info('BleScanner: Emitted empty initial list');
      }

      // Listen to scan results
      FlutterBluePlus.scanResults.listen((results) {
        LoggerService.info('BleScanner: Received ${results.length} scan results');
        final filteredDevices = <BleDeviceModel>[];
        
        for (final result in results) {
          final device = result.device;
          final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
          
          LoggerService.debug('BleScanner: Found BLE device: $deviceName');
          
          // Filter for Forma devices
          if (deviceName.startsWith(BleConstants.formaDevicePrefix)) {
            final deviceId = device.remoteId.toString();
            final deviceModel = BleDeviceModel(
              id: deviceId,
              name: deviceName,
              platformName: device.platformName,
              rssi: result.rssi,
              isConnectable: result.advertisementData.connectable,
              isConnected: device.isConnected,
              serviceUuids: result.advertisementData.serviceUuids.map((uuid) => uuid.toString()).toList(),
              lastSeen: DateTime.now(),
              manufacturerData: result.advertisementData.manufacturerData.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            );
            
            // Store in local discovered devices map
            discoveredDevices[deviceId] = deviceModel;
            filteredDevices.add(deviceModel);
            
            LoggerService.info('BleScanner: Found device $deviceName ($deviceId)');
          }
        }
        
        if (filteredDevices.isNotEmpty) {
          LoggerService.info('BleScanner: Found ${filteredDevices.length} Forma devices');
        }
        
        // Only add to controller if it's not closed and we're still scanning
        if (!_scanController.isClosed && _isScanning) {
          final deviceList = discoveredDevices.values.toList();
          LoggerService.info('BleScanner: Emitting ${deviceList.length} devices to stream');
          _scanController.add(deviceList);
        } else {
          LoggerService.warning('BleScanner: Cannot emit devices - controller closed: ${_scanController.isClosed}, scanning: $_isScanning');
        }
      });

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: timeout ?? BleConstants.scanTimeout,
        withServices: serviceUuids?.map((uuid) => Guid(uuid)).toList() ?? [],
      );

      // Set up timeout
      _scanTimer = Timer(timeout ?? BleConstants.scanTimeout, () {
        LoggerService.info('BleScanner: Scan timeout reached');
        stopScan();
      });

      yield* _scanController.stream;
      
    } catch (e) {
      LoggerService.error('BleScanner: Scan error - $e');
      _isScanning = false;
      throw DeviceFailure('Failed to scan for devices: $e', 'scan_error');
    }
  }

  Future<void> stopScan() async {
    try {
      if (_isScanning) {
        LoggerService.info('BleScanner: Stopping scan');
        _isScanning = false; // Set this first to stop new events
        
        await FlutterBluePlus.stopScan();
        _scanTimer?.cancel();
        _scanTimer = null;
        
        LoggerService.info('BleScanner: Scan stopped successfully');
      }
    } catch (e) {
      LoggerService.error('BleScanner: Error stopping scan - $e');
      _isScanning = false; // Ensure state is correct even if stop fails
    }
  }

  void dispose() {
    LoggerService.info('BleScanner: Disposing scanner');
    
    // Stop scanning first to prevent new events
    _isScanning = false;
    _scanTimer?.cancel();
    
    // Close scan controller if not already closed
    if (!_scanController.isClosed) {
      _scanController.close();
    }
  }
}