import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/authentication_state_entity.dart';
import '../repositories/authentication_repository.dart';

/// Use case for retrieving the authentication status of a device
/// 
/// This use case provides information about the current authentication state
/// including whether the device is authenticated, session validity, and error details
class GetAuthenticationStatusUsecase {
  final AuthenticationRepository _repository;
  
  GetAuthenticationStatusUsecase(this._repository);
  
  /// Get the current authentication status for a device
  /// 
  /// [deviceId] - The ID of the device to check
  /// 
  /// Returns [AuthenticationStateEntity] with current authentication information
  /// or [Failure] if the status cannot be retrieved
  Future<Either<Failure, AuthenticationStateEntity>> call(String deviceId) async {
    // Validate input
    if (deviceId.isEmpty) {
      return const Left(DeviceFailure(
        'Device ID cannot be empty',
        'invalid_device_id'
      ));
    }
    
    // Get authentication state from repository
    return await _repository.getAuthenticationState(deviceId);
  }
  
  /// Check if a device is currently authenticated
  /// 
  /// [deviceId] - The ID of the device to check
  /// 
  /// Returns true if the device is fully authenticated with a valid session
  Future<Either<Failure, bool>> isDeviceAuthenticated(String deviceId) async {
    final result = await call(deviceId);
    
    return result.fold(
      (failure) => Left(failure),
      (authState) => Right(authState.isFullyAuthenticated && !authState.hasTimedOut),
    );
  }
  
  /// Get authentication progress percentage for UI display
  /// 
  /// [deviceId] - The ID of the device to check
  /// 
  /// Returns progress percentage (0-100) or failure
  Future<Either<Failure, int>> getAuthenticationProgress(String deviceId) async {
    final result = await call(deviceId);
    
    return result.fold(
      (failure) => Left(failure),
      (authState) => Right(authState.progressPercentage),
    );
  }
  
  /// Get user-friendly authentication status description
  /// 
  /// [deviceId] - The ID of the device to check
  /// 
  /// Returns status description for UI display or failure
  Future<Either<Failure, String>> getStatusDescription(String deviceId) async {
    final result = await call(deviceId);
    
    return result.fold(
      (failure) => Left(failure),
      (authState) => Right(authState.statusDescription),
    );
  }
}