import '../../../../../core/services/logger_service.dart';
import '../../../../../core/errors/failures.dart';

class BleErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is Failure) {
      return getConnectionErrorMessage(error);
    }
    
    return 'An unexpected error occurred: ${error.toString()}';
  }

  static String getConnectionErrorMessage(Failure failure) {
    LoggerService.debug('BleErrorHandler: Converting failure to user message - Code: ${failure.code}');
    
    switch (failure.code) {
      case 'device_not_found':
        return 'Device not found. Please scan for devices first, then connect immediately after the device appears in the list.';
      case 'connection_timeout':
        return 'Connection timed out. Move closer to the device and try again.';
      case 'gatt_error':
        return 'Connection error. The device may be busy or connected to another phone. Try turning the device off and on, then reconnect.';
      case 'already_connected':
        return 'Device is already connected to this or another device. Check if it\'s connected elsewhere.';
      case 'device_disconnected':
      case 'connection_lost':
        return 'Device disconnected during connection. Please check the device battery and try again.';
      case 'disconnection_error':
        return 'Failed to disconnect device. The device may have already disconnected or is out of range.';
      case 'disconnection_timeout':
        return 'Disconnection timed out. The device may be out of range but should disconnect automatically.';
      case 'bluetooth_disabled':
      case 'bluetooth_unavailable':
        return 'Bluetooth is disabled. Please enable Bluetooth in your phone settings.';
      case 'permission_denied':
      case 'permission_request_error':
        return 'Bluetooth permissions required. Please grant all requested permissions in Settings.';
      case 'scan_error':
        return 'Failed to scan for devices. Please enable Bluetooth and location services.';
      case 'device_busy':
        return 'Device is busy with another connection. Wait a moment and try again.';
      case 'pairing_failed':
        return 'Pairing failed. Reset the device if possible and try again.';
      case 'connection_verification_failed':
        return 'Connection established but verification failed. The device may have disconnected immediately after connecting.';
      case 'connection_error':
      default:
        return 'Connection failed. Ensure the Forma device is in pairing mode, nearby (within 3 meters), and not connected to another device.';
    }
  }

  static bool shouldRetryConnection(Failure failure) {
    // Retry for temporary connection issues
    const retryableCodes = [
      'connection_timeout',
      'device_disconnected',
      'connection_lost',
      'bluetooth_unavailable',
    ];
    
    return retryableCodes.contains(failure.code);
  }
}