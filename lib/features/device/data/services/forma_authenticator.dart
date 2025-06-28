import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/authentication_state_entity.dart';
import '../../domain/entities/authentication_session_entity.dart';
import '../datasources/ble_security_datasource.dart';

class FormaAuthenticator {
  final BleSecurityDataSource _securityDataSource;
  final Uint8List _sharedSecret;
  
  Timer? _authTimeoutTimer;
  AuthenticationStateEntity? _currentAuthState;
  AuthenticationSessionEntity? _currentSession;
  
  FormaAuthenticator({
    required BleSecurityDataSource securityDataSource,
    Uint8List? sharedSecret,
  }) : _securityDataSource = securityDataSource,
       _sharedSecret = sharedSecret ?? BleConstants.testSharedSecret;
  
  /// Perform full bidirectional authentication with the device
  Future<AuthenticationSessionEntity> authenticate(BluetoothDevice device) async {
    LoggerService.info('FormaAuthenticator: Starting bidirectional authentication for device ${device.remoteId}');
    
    final deviceId = device.remoteId.toString();
    final sessionId = _generateSessionId();
    
    // Initialize authentication state
    _currentAuthState = AuthenticationStateEntity(
      deviceId: deviceId,
      authState: AuthState.none,
      startTime: DateTime.now(),
      isInProgress: true,
    );
    
    // Initialize session
    _currentSession = AuthenticationSessionEntity(
      deviceId: deviceId,
      sessionId: sessionId,
      startTime: DateTime.now(),
      deviceIdBytes: await _getDeviceIdBytes(device),
      isActive: true,
      deviceName: device.platformName,
      deviceMacAddress: device.remoteId.toString(),
    );
    
    try {
      // Set up authentication timeout
      _startAuthenticationTimeout();
      
      // Discover authentication service and characteristics
      await _securityDataSource.discoverAuthenticationService(device);
      
      // Phase 1: Authenticate app to device
      await _authenticateAppToDevice();
      
      // Phase 2: Authenticate device to app
      await _authenticateDeviceToApp();
      
      // Authentication completed successfully
      _currentAuthState = _currentAuthState!.copyWith(
        authState: AuthState.fullyAuthenticated,
        completionTime: DateTime.now(),
        isInProgress: false,
      );
      
      _currentSession = _currentSession!.copyWith(
        lastActivityTime: DateTime.now(),
      );
      
      _cancelAuthenticationTimeout();
      
      LoggerService.info('FormaAuthenticator: ✅ Full bidirectional authentication successful for ${device.platformName}');
      
      return _currentSession!;
      
    } catch (e) {
      LoggerService.error('FormaAuthenticator: ❌ Authentication failed - $e');
      
      _currentAuthState = _currentAuthState!.copyWith(
        authState: AuthState.none,
        error: e.toString(),
        isInProgress: false,
      );
      
      _currentSession = _currentSession!.copyWith(
        isActive: false,
        lastActivityTime: DateTime.now(),
      );
      
      _cancelAuthenticationTimeout();
      
      rethrow;
    }
  }
  
  /// Phase 1: Authenticate app to device
  Future<void> _authenticateAppToDevice() async {
    LoggerService.info('FormaAuthenticator: 📱 Phase 1 - Authenticating app to device');
    
    try {
      // Update state for phase 1
      _currentAuthState = _currentAuthState!.copyWith(
        phase1Attempts: _currentAuthState!.phase1Attempts + 1,
        lastAttemptTime: DateTime.now(),
      );
      
      // Step 1: Read device challenge
      final deviceChallenge = await _securityDataSource.readDeviceChallenge();
      LoggerService.info('FormaAuthenticator: Received device challenge (${deviceChallenge.length} bytes)');
      LoggerService.debug('FormaAuthenticator: Device challenge: ${_bytesToHex(deviceChallenge)}');
      
      // Update session with device challenge
      _currentSession = _currentSession!.copyWith(
        deviceChallenge: deviceChallenge,
        lastActivityTime: DateTime.now(),
      );
      
      // Step 2: Calculate HMAC response
      final appResponse = _buildAuthResponse(
        _sharedSecret,
        _currentSession!.deviceIdBytes,
        deviceChallenge,
      );
      
      LoggerService.debug('FormaAuthenticator: Calculated app response: ${_bytesToHex(appResponse)}');
      
      // Step 3: Send response to device
      await _securityDataSource.sendAppResponse(appResponse);
      LoggerService.info('FormaAuthenticator: App response sent to device');
      
      // Update session with app response
      _currentSession = _currentSession!.copyWith(
        appResponse: appResponse,
        lastActivityTime: DateTime.now(),
      );
      
      // Step 4: Wait for authentication status to change to 1 (app authenticated)
      await _securityDataSource.waitForAuthenticationStatus(
        BleConstants.authStateAppAuthenticated,
        timeout: const Duration(seconds: 5),
      );
      
      // Update authentication state
      _currentAuthState = _currentAuthState!.copyWith(
        authState: AuthState.appAuthenticated,
        hasAppAuthenticated: true,
      );
      
      LoggerService.info('FormaAuthenticator: ✅ Phase 1 complete - App authenticated to device');
      
    } catch (e) {
      LoggerService.error('FormaAuthenticator: ❌ Phase 1 failed - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'App authentication failed: ${e.toString()}',
        'app_auth_failed'
      );
    }
  }
  
  /// Phase 2: Authenticate device to app
  Future<void> _authenticateDeviceToApp() async {
    LoggerService.info('FormaAuthenticator: 🔐 Phase 2 - Authenticating device to app');
    
    try {
      // Update state for phase 2
      _currentAuthState = _currentAuthState!.copyWith(
        phase2Attempts: _currentAuthState!.phase2Attempts + 1,
        lastAttemptTime: DateTime.now(),
      );
      
      // Step 1: Generate random challenge for device
      final appChallenge = _generateRandomChallenge();
      LoggerService.info('FormaAuthenticator: Generated app challenge (${appChallenge.length} bytes)');
      LoggerService.debug('FormaAuthenticator: App challenge: ${_bytesToHex(appChallenge)}');
      
      // Update session with app challenge
      _currentSession = _currentSession!.copyWith(
        appChallenge: appChallenge,
        lastActivityTime: DateTime.now(),
      );
      
      // Step 2: Send challenge to device
      await _securityDataSource.sendAppChallenge(appChallenge);
      LoggerService.info('FormaAuthenticator: App challenge sent to device');
      
      // Step 3: Read device response
      final deviceResponse = await _securityDataSource.readDeviceResponse();
      LoggerService.info('FormaAuthenticator: Received device response (${deviceResponse.length} bytes)');
      LoggerService.debug('FormaAuthenticator: Device response: ${_bytesToHex(deviceResponse)}');
      
      // Update session with device response
      _currentSession = _currentSession!.copyWith(
        deviceResponse: deviceResponse,
        lastActivityTime: DateTime.now(),
      );
      
      // Step 4: Verify device response
      final expectedResponse = _buildAuthResponse(
        _sharedSecret,
        _currentSession!.deviceIdBytes,
        appChallenge,
      );
      
      LoggerService.debug('FormaAuthenticator: Expected response: ${_bytesToHex(expectedResponse)}');
      
      if (!_compareResponses(expectedResponse, deviceResponse)) {
        throw const DeviceFailure(
          'Device authentication failed: Invalid HMAC response',
          'device_auth_failed'
        );
      }
      
      LoggerService.info('FormaAuthenticator: ✅ Device response verified successfully');
      
      // Step 5: Verify full authentication status
      await _securityDataSource.waitForAuthenticationStatus(
        BleConstants.authStateFullyAuthenticated,
        timeout: const Duration(seconds: 5),
      );
      
      // Update authentication state
      _currentAuthState = _currentAuthState!.copyWith(
        hasDeviceAuthenticated: true,
      );
      
      LoggerService.info('FormaAuthenticator: ✅ Phase 2 complete - Device authenticated to app');
      
    } catch (e) {
      LoggerService.error('FormaAuthenticator: ❌ Phase 2 failed - $e');
      
      if (e is DeviceFailure) {
        rethrow;
      }
      
      throw DeviceFailure(
        'Device authentication failed: ${e.toString()}',
        'device_auth_failed'
      );
    }
  }
  
  /// Calculate HMAC-SHA256 for authentication
  Uint8List _calculateHMAC(Uint8List secret, Uint8List deviceId, Uint8List challenge) {
    // Combine device ID (4 bytes) + challenge (16 bytes) = 20 bytes
    final input = Uint8List.fromList([...deviceId, ...challenge]);
    
    // Calculate HMAC-SHA256
    final hmac = Hmac(sha256, secret);
    final digest = hmac.convert(input);
    
    // Return first 16 bytes (truncated for BLE efficiency)
    return Uint8List.fromList(digest.bytes.take(BleConstants.hmacLength).toList());
  }
  
  /// Build authentication response (HMAC + Device ID)
  Uint8List _buildAuthResponse(Uint8List secret, Uint8List deviceId, Uint8List challenge) {
    // Calculate 16-byte HMAC
    final hmacResult = _calculateHMAC(secret, deviceId, challenge);
    
    // Build response: 16 bytes HMAC + 4 bytes device ID = 20 bytes total
    final response = Uint8List(BleConstants.authResponseLength);
    response.setRange(0, BleConstants.hmacLength, hmacResult);      // HMAC
    response.setRange(BleConstants.hmacLength, BleConstants.authResponseLength, deviceId); // Device ID
    
    return response;
  }
  
  /// Generate cryptographically secure random challenge
  Uint8List _generateRandomChallenge() {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(BleConstants.challengeLength, (_) => random.nextInt(256))
    );
  }
  
  /// Get device ID from device MAC address
  /// 
  /// Extracts the last 4 bytes from the device's MAC address to create a unique
  /// device identifier for HMAC authentication. This ensures each device has
  /// a consistent, unique ID based on its hardware address.
  Future<Uint8List> _getDeviceIdBytes(BluetoothDevice device) async {
    try {
      final macAddress = device.remoteId.toString();
      LoggerService.debug('FormaAuthenticator: Extracting device ID from MAC: $macAddress');
      
      // Convert MAC address string to bytes
      final deviceIdBytes = _macAddressToDeviceId(macAddress);
      
      LoggerService.debug('FormaAuthenticator: Device ID bytes: ${deviceIdBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':')}');
      return deviceIdBytes;
      
    } catch (e) {
      LoggerService.error('FormaAuthenticator: Failed to extract device ID from MAC address: $e');
      throw const DeviceFailure(
        'Failed to extract device ID from device',
        'device_id_extraction_failed'
      );
    }
  }
  
  /// Convert MAC address string to 4-byte device ID
  /// 
  /// Takes the first 4 bytes of the MAC address to create a unique device identifier.
  /// Format: "XX:XX:XX:XX:XX:XX" -> [byte0, byte1, byte2, byte3] (first 4 bytes)
  Uint8List _macAddressToDeviceId(String macAddress) {
    // Remove any whitespace and convert to uppercase
    final cleanMac = macAddress.trim().toUpperCase();
    
    // Validate MAC address format (XX:XX:XX:XX:XX:XX)
    final macPattern = RegExp(r'^([0-9A-F]{2}:){5}[0-9A-F]{2}$');
    if (!macPattern.hasMatch(cleanMac)) {
      throw FormatException('Invalid MAC address format: $macAddress');
    }
    
    // Split by ':' and convert each hex pair to byte
    final macParts = cleanMac.split(':');
    if (macParts.length != 6) {
      throw FormatException('MAC address must have 6 byte pairs: $macAddress');
    }
    
    // Convert hex strings to bytes and take first 4 bytes for device ID
    final macBytes = macParts.map((hex) => int.parse(hex, radix: 16)).toList();
    final deviceIdBytes = macBytes.sublist(0, 4); // Take first 4 bytes (index 0-3)
    
    return Uint8List.fromList(deviceIdBytes);
  }
  
  /// Compare two responses using constant-time comparison to prevent timing attacks
  bool _compareResponses(Uint8List expected, Uint8List actual) {
    if (expected.length != actual.length) return false;
    
    // Constant-time comparison to prevent timing attacks
    int result = 0;
    for (int i = 0; i < expected.length; i++) {
      result |= expected[i] ^ actual[i];
    }
    return result == 0;
  }
  
  /// Generate unique session ID
  String _generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random.secure().nextInt(999999);
    return 'session_${timestamp}_$random';
  }
  
  /// Start authentication timeout timer
  void _startAuthenticationTimeout() {
    _authTimeoutTimer?.cancel();
    
    _authTimeoutTimer = Timer(BleConstants.authTimeout, () {
      LoggerService.error('FormaAuthenticator: Authentication timeout after ${BleConstants.authTimeout.inSeconds} seconds');
      
      throw const DeviceFailure(
        'Authentication timed out. Please ensure the device is nearby and responsive.',
        'auth_timeout'
      );
    });
  }
  
  /// Cancel authentication timeout timer
  void _cancelAuthenticationTimeout() {
    _authTimeoutTimer?.cancel();
    _authTimeoutTimer = null;
  }
  
  /// Convert bytes to hex string for debugging
  String _bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }
  
  /// Get current authentication state
  AuthenticationStateEntity? get currentAuthState => _currentAuthState;
  
  /// Get current session
  AuthenticationSessionEntity? get currentSession => _currentSession;
  
  /// Check if currently authenticated
  bool get isAuthenticated => 
      _currentAuthState?.authState == AuthState.fullyAuthenticated &&
      _currentSession?.isValid == true;
  
  /// Dispose resources
  void dispose() {
    LoggerService.info('FormaAuthenticator: Disposing authenticator');
    _cancelAuthenticationTimeout();
    _securityDataSource.dispose();
  }
}