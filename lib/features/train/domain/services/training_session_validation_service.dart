import '../entities/training_profile_entity.dart';
import '../entities/repetition_entity.dart';

/// Validation service for training session pre-start checks
class TrainingSessionValidationService {
  /// Validate training session prerequisites
  ValidationResult validate({
    required TrainingProfileEntity profile,
    required bool isDeviceConnected,
    required bool hasMaxPullData,
  }) {
    // Check 1: Device connection
    if (!isDeviceConnected) {
      return const ValidationResult.deviceNotConnected();
    }

    // Check 2: Percentage modes need max pull data
    if (_requiresMaxPullData(profile.targetPowerMode)) {
      if (!hasMaxPullData) {
        return ValidationResult.maxPullDataMissing(profile.deviceId);
      }
    }

    return const ValidationResult.success();
  }

  /// Check if target power mode requires max pull data
  bool _requiresMaxPullData(TargetPowerMode mode) {
    return mode == TargetPowerMode.percentMaxPull ||
        mode == TargetPowerMode.percentTodaysMaxPull;
  }
}

/// Sealed class representing validation results
sealed class ValidationResult {
  const ValidationResult();

  const factory ValidationResult.success() = ValidationSuccess;
  const factory ValidationResult.deviceNotConnected() = DeviceNotConnected;
  const factory ValidationResult.maxPullDataMissing(String deviceId) =
      MaxPullDataMissing;
}

/// Success state
class ValidationSuccess extends ValidationResult {
  const ValidationSuccess();
}

/// Device not connected error
class DeviceNotConnected extends ValidationResult {
  const DeviceNotConnected();
}

/// Max pull data missing error
class MaxPullDataMissing extends ValidationResult {
  final String deviceId;
  const MaxPullDataMissing(this.deviceId);
}
