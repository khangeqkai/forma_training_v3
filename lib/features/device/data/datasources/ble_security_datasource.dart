import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';

abstract class BleSecurityDataSource {
  /// Discover authentication service and characteristics
  Future<void> discoverAuthenticationService(BluetoothDevice device);
  
  /// Read device challenge (Phase 1)
  Future<Uint8List> readDeviceChallenge();
  
  /// Send app response to device challenge (Phase 1)
  Future<void> sendAppResponse(Uint8List response);
  
  /// Send app challenge to device (Phase 2)
  Future<void> sendAppChallenge(Uint8List challenge);
  
  /// Read device response to app challenge (Phase 2)
  Future<Uint8List> readDeviceResponse();
  
  /// Read authentication status
  Future<int> readAuthenticationStatus();
  
  /// Wait for authentication status to reach expected value
  Future<void> waitForAuthenticationStatus(int expectedStatus, {Duration? timeout});
  
  /// Check if authentication characteristics are available
  bool get hasAuthenticationCharacteristics;
  
  /// Clean up resources
  void dispose();
}

class BleSecurityDataSourceImpl implements BleSecurityDataSource {
  BluetoothCharacteristic? _deviceChallengeChar;
  BluetoothCharacteristic? _appResponseChar;
  BluetoothCharacteristic? _appChallengeChar;
  BluetoothCharacteristic? _deviceResponseChar;
  BluetoothCharacteristic? _authStatusChar;
  
  BluetoothService? _authService;
  
  @override
  Future<void> discoverAuthenticationService(BluetoothDevice device) async {
    LoggerService.info('BleSecurityDataSource: Discovering authentication service for device ${device.remoteId}');
    
    try {
      // Discover services
      final services = await device.discoverServices();
      LoggerService.info('BleSecurityDataSource: Discovered ${services.length} services');
      
      // Find authentication service
      _authService = services.firstWhere(
        (service) => service.serviceUuid.toString().toUpperCase() == 
                     BleConstants.customServiceUuid.toUpperCase(),
        orElse: () => throw const DeviceFailure(
          'Authentication service not found. Device may not support secure authentication.',
          'auth_service_not_found'
        ),
      );
      
      LoggerService.info('BleSecurityDataSource: Found authentication service');
      
      // Discover characteristics
      await _discoverAuthenticationCharacteristics();
      
      LoggerService.info('BleSecurityDataSource: Authentication service discovery completed');
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Service discovery failed - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to discover authentication service: ${e.toString()}',
        'service_discovery_error'
      );
    }
  }
  
  Future<void> _discoverAuthenticationCharacteristics() async {
    if (_authService == null) {
      throw const DeviceFailure(
        'Authentication service not available',
        'service_not_available'
      );
    }
    
    final characteristics = _authService!.characteristics;
    LoggerService.info('BleSecurityDataSource: Found ${characteristics.length} characteristics in auth service');
    
    // Map characteristics by UUID
    for (final char in characteristics) {
      final uuid = char.characteristicUuid.toString().toUpperCase();
      LoggerService.debug('BleSecurityDataSource: Found characteristic: $uuid');
      
      switch (uuid) {
        case BleConstants.deviceChallengeUuid:
          _deviceChallengeChar = char;
          LoggerService.info('BleSecurityDataSource: Device challenge characteristic found');
          break;
        case BleConstants.appResponseUuid:
          _appResponseChar = char;
          LoggerService.info('BleSecurityDataSource: App response characteristic found');
          break;
        case BleConstants.appChallengeUuid:
          _appChallengeChar = char;
          LoggerService.info('BleSecurityDataSource: App challenge characteristic found');
          break;
        case BleConstants.deviceResponseUuid:
          _deviceResponseChar = char;
          LoggerService.info('BleSecurityDataSource: Device response characteristic found');
          break;
        case BleConstants.authStatusUuid:
          _authStatusChar = char;
          LoggerService.info('BleSecurityDataSource: Auth status characteristic found');
          break;
      }
    }
    
    // Verify all required characteristics are found
    _validateCharacteristics();
  }
  
  void _validateCharacteristics() {
    final missing = <String>[];
    
    if (_deviceChallengeChar == null) missing.add('Device Challenge');
    if (_appResponseChar == null) missing.add('App Response');
    if (_appChallengeChar == null) missing.add('App Challenge');
    if (_deviceResponseChar == null) missing.add('Device Response');
    if (_authStatusChar == null) missing.add('Auth Status');
    
    if (missing.isNotEmpty) {
      final missingList = missing.join(', ');
      LoggerService.error('BleSecurityDataSource: Missing authentication characteristics: $missingList');
      throw DeviceFailure(
        'Missing authentication characteristics: $missingList. Device may not support secure authentication.',
        'missing_auth_characteristics'
      );
    }
    
    LoggerService.info('BleSecurityDataSource: All authentication characteristics validated');
  }
  
  @override
  Future<Uint8List> readDeviceChallenge() async {
    LoggerService.info('BleSecurityDataSource: Reading device challenge');
    
    try {
      if (_deviceChallengeChar == null) {
        throw const DeviceFailure(
          'Device challenge characteristic not available',
          'characteristic_not_available'
        );
      }
      
      final data = await _deviceChallengeChar!.read();
      
      if (data.length != BleConstants.challengeLength) {
        throw DeviceFailure(
          'Invalid device challenge length: expected ${BleConstants.challengeLength}, got ${data.length}',
          'invalid_challenge_length'
        );
      }
      
      LoggerService.info('BleSecurityDataSource: Device challenge read successfully (${data.length} bytes)');
      LoggerService.debug('BleSecurityDataSource: Challenge: ${_bytesToHex(data)}');
      
      return Uint8List.fromList(data);
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Failed to read device challenge - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to read device challenge: ${e.toString()}',
        'read_challenge_error'
      );
    }
  }
  
  @override
  Future<void> sendAppResponse(Uint8List response) async {
    LoggerService.info('BleSecurityDataSource: Sending app response');
    
    try {
      if (_appResponseChar == null) {
        throw const DeviceFailure(
          'App response characteristic not available',
          'characteristic_not_available'
        );
      }
      
      if (response.length != BleConstants.authResponseLength) {
        throw DeviceFailure(
          'Invalid app response length: expected ${BleConstants.authResponseLength}, got ${response.length}',
          'invalid_response_length'
        );
      }
      
      LoggerService.debug('BleSecurityDataSource: App response: ${_bytesToHex(response)}');
      
      await _appResponseChar!.write(response);
      
      LoggerService.info('BleSecurityDataSource: App response sent successfully');
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Failed to send app response - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to send app response: ${e.toString()}',
        'send_response_error'
      );
    }
  }
  
  @override
  Future<void> sendAppChallenge(Uint8List challenge) async {
    LoggerService.info('BleSecurityDataSource: Sending app challenge');
    
    try {
      if (_appChallengeChar == null) {
        throw const DeviceFailure(
          'App challenge characteristic not available',
          'characteristic_not_available'
        );
      }
      
      if (challenge.length != BleConstants.challengeLength) {
        throw DeviceFailure(
          'Invalid app challenge length: expected ${BleConstants.challengeLength}, got ${challenge.length}',
          'invalid_challenge_length'
        );
      }
      
      LoggerService.debug('BleSecurityDataSource: App challenge: ${_bytesToHex(challenge)}');
      
      await _appChallengeChar!.write(challenge);
      
      LoggerService.info('BleSecurityDataSource: App challenge sent successfully');
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Failed to send app challenge - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to send app challenge: ${e.toString()}',
        'send_challenge_error'
      );
    }
  }
  
  @override
  Future<Uint8List> readDeviceResponse() async {
    LoggerService.info('BleSecurityDataSource: Reading device response');
    
    try {
      if (_deviceResponseChar == null) {
        throw const DeviceFailure(
          'Device response characteristic not available',
          'characteristic_not_available'
        );
      }
      
      // Give device time to calculate response
      await Future.delayed(const Duration(milliseconds: 100));
      
      final data = await _deviceResponseChar!.read();
      
      if (data.length != BleConstants.authResponseLength) {
        throw DeviceFailure(
          'Invalid device response length: expected ${BleConstants.authResponseLength}, got ${data.length}',
          'invalid_response_length'
        );
      }
      
      LoggerService.info('BleSecurityDataSource: Device response read successfully (${data.length} bytes)');
      LoggerService.debug('BleSecurityDataSource: Response: ${_bytesToHex(data)}');
      
      return Uint8List.fromList(data);
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Failed to read device response - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to read device response: ${e.toString()}',
        'read_response_error'
      );
    }
  }
  
  @override
  Future<int> readAuthenticationStatus() async {
    try {
      if (_authStatusChar == null) {
        throw const DeviceFailure(
          'Authentication status characteristic not available',
          'characteristic_not_available'
        );
      }
      
      final data = await _authStatusChar!.read();
      
      if (data.isEmpty) {
        throw const DeviceFailure(
          'Empty authentication status response',
          'empty_status_response'
        );
      }
      
      final status = data[0];
      LoggerService.debug('BleSecurityDataSource: Authentication status: $status');
      
      return status;
      
    } catch (e) {
      LoggerService.error('BleSecurityDataSource: Failed to read authentication status - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Failed to read authentication status: ${e.toString()}',
        'read_status_error'
      );
    }
  }
  
  @override
  Future<void> waitForAuthenticationStatus(int expectedStatus, {Duration? timeout}) async {
    final waitTimeout = timeout ?? const Duration(seconds: 5);
    final endTime = DateTime.now().add(waitTimeout);
    
    LoggerService.info('BleSecurityDataSource: Waiting for auth status $expectedStatus');
    
    while (DateTime.now().isBefore(endTime)) {
      try {
        final currentStatus = await readAuthenticationStatus();
        
        if (currentStatus == expectedStatus) {
          LoggerService.info('BleSecurityDataSource: Auth status $expectedStatus reached');
          return;
        }
        
        LoggerService.debug('BleSecurityDataSource: Current status: $currentStatus, waiting for: $expectedStatus');
        
        // Wait before next check
        await Future.delayed(const Duration(milliseconds: 100));
        
      } catch (e) {
        LoggerService.warning('BleSecurityDataSource: Status check failed, retrying: $e');
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    
    throw DeviceFailure(
      'Authentication status $expectedStatus not reached within ${waitTimeout.inSeconds} seconds',
      'auth_status_timeout'
    );
  }
  
  @override
  bool get hasAuthenticationCharacteristics {
    return _deviceChallengeChar != null &&
           _appResponseChar != null &&
           _appChallengeChar != null &&
           _deviceResponseChar != null &&
           _authStatusChar != null;
  }
  
  @override
  void dispose() {
    LoggerService.info('BleSecurityDataSource: Disposing security data source');
    
    _deviceChallengeChar = null;
    _appResponseChar = null;
    _appChallengeChar = null;
    _deviceResponseChar = null;
    _authStatusChar = null;
    _authService = null;
  }
  
  String _bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }
}