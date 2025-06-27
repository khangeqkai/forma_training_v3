import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/authentication_session_entity.dart';
import '../repositories/authentication_repository.dart';

/// Use case for authenticating a BLE device using HMAC-SHA256 bidirectional authentication
/// 
/// This use case encapsulates the business logic for performing secure device authentication
/// and returns an authenticated session that can be used for secure communication
class AuthenticateDeviceUsecase {
  final AuthenticationRepository _repository;
  
  AuthenticateDeviceUsecase(this._repository);
  
  /// Authenticate a device and establish a secure session
  /// 
  /// [device] - The Bluetooth device to authenticate
  /// 
  /// Returns [AuthenticationSessionEntity] on successful authentication
  /// or [Failure] if authentication fails
  Future<Either<Failure, AuthenticationSessionEntity>> call(
    BluetoothDevice device
  ) async {
    // Validate input parameters
    if (!device.isConnected) {
      return const Left(DeviceFailure(
        'Device must be connected before authentication',
        'device_not_connected'
      ));
    }
    
    // Check if device name indicates it's a Forma device
    final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
    if (!deviceName.startsWith('Forma#')) {
      return const Left(DeviceFailure(
        'Device is not a Forma device. Only Forma devices support secure authentication.',
        'invalid_device_type'
      ));
    }
    
    // Perform authentication through repository
    return await _repository.authenticateDevice(device);
  }
}