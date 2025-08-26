import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';
import '../repositories/max_pull_session_repository.dart';
import '../services/device_hand_validation_service.dart';

/// Use case to validate if a device has sufficient data for endurance training
class ValidateDeviceHandDataUseCase {
  final MaxPullSessionRepository _repository;
  final DeviceHandValidationService _validationService;
  
  ValidateDeviceHandDataUseCase(this._repository)
      : _validationService = DeviceHandValidationService();
  
  /// Validate if device has sufficient data for the specified target hands
  Future<Either<Failure, DeviceHandValidationResult>> call({
    required String userId,
    required String deviceId,
    required String deviceName,
    required TargetHands targetHands,
  }) async {
    try {
      // Get all sessions for this device
      final sessionsResult = await _repository.getMaxPullSessionsByDevice(
        userId,
        deviceId,
      );
      
      return sessionsResult.fold(
        (failure) => Left(failure),
        (sessions) {
          final hasAnyData = sessions.isNotEmpty;
          
          // Check if device has valid data for target hands
          final hasValidData = _validationService.hasValidDataForTargetHands(
            deviceSessions: sessions,
            targetHands: targetHands,
          );
          
          if (!hasValidData) {
            final errorMessage = _validationService.getValidationErrorMessage(
              deviceName: deviceName,
              targetHands: targetHands,
              hasAnyData: hasAnyData,
              deviceSessions: sessions,
            );
            
            return Right(DeviceHandValidationResult(
              isValid: false,
              errorMessage: errorMessage,
              sessionCount: sessions.length,
              statistics: null,
            ));
          }
          
          // Calculate statistics for valid data
          final statistics = _validationService.calculateDeviceHandStatistics(
            deviceSessions: sessions,
            targetHands: targetHands,
          );
          
          return Right(DeviceHandValidationResult(
            isValid: true,
            errorMessage: null,
            sessionCount: sessions.length,
            statistics: statistics,
          ));
        },
      );
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to validate device data: $e',
        'device_validation_error',
      ));
    }
  }
}

/// Result of device + hand data validation
class DeviceHandValidationResult {
  final bool isValid;
  final String? errorMessage;
  final int sessionCount;
  final DeviceHandStatistics? statistics;
  
  const DeviceHandValidationResult({
    required this.isValid,
    this.errorMessage,
    required this.sessionCount,
    this.statistics,
  });
}