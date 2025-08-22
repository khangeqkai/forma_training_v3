import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/endurance_profile_entity.dart';
import '../entities/max_pull_session_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../presentation/providers/max_pull_session_providers.dart';

/// Service for validating endurance training requirements at runtime
class EnduranceTrainingValidationService {
  final Ref ref;

  const EnduranceTrainingValidationService(this.ref);

  /// Validate device data requirements for the profile at training start time
  Future<ValidationResult> validateDeviceDataRequirements(EnduranceProfileEntity profile) async {
    final authState = ref.read(authControllerProvider);
    if (authState.user == null) {
      return const ValidationResult(false, 'User not authenticated');
    }

    // All modes require device selection for force readings
    if (profile.preferredDeviceId == null) {
      return const ValidationResult(false, 'Please select a training device for this profile');
    }

    // Get device information
    final deviceState = ref.read(trainingDeviceControllerProvider);
    final selectedDevice = deviceState.devices
        .where((device) => device.id == profile.preferredDeviceId)
        .firstOrNull;

    if (selectedDevice == null) {
      return const ValidationResult(false, 'Selected training device not found. Please update the profile.');
    }

    // For manual mode, only device existence is required (no historical data validation)
    if (profile.powerMode == PowerMode.manual) {
      return const ValidationResult(true, null);
    }

    // For percentage modes, validate device has required historical data
    try {
      final validationUseCase = ref.read(validateDeviceHandDataUsecaseProvider);
      final validationResult = await validationUseCase.call(
        userId: authState.user!.id,
        deviceId: selectedDevice.id,
        deviceName: selectedDevice.nickname,
        targetHands: profile.targetHands,
      );

      final result = validationResult.fold(
        (failure) => ValidationResult(false, 'Failed to validate device data: ${failure.message}'),
        (validationData) {
          if (!validationData.isValid) {
            // Customize error messages based on power mode
            final customMessage = getCustomErrorMessage(
              profile.powerMode,
              selectedDevice.nickname,
              validationData.errorMessage ?? 'Unknown validation error',
            );
            return ValidationResult(false, customMessage);
          }
          
          return const ValidationResult(true, null);
        },
      );
      
      // If historical validation failed, return early
      if (!result.isValid) {
        return result;
      }
      
      // Additional validation for "% Today's Max Pull" mode
      if (profile.powerMode == PowerMode.percentTodaysMaxPull) {
        final todayValidation = await validateTodaysMaxPullRequirement(
          profile,
          authState.user!.id,
          selectedDevice.id,
          selectedDevice.nickname,
        );
        return todayValidation;
      }
      
      return const ValidationResult(true, null);
    } catch (e) {
      return ValidationResult(false, 'Error validating device data: $e');
    }
  }

  /// Additional validation specifically for "% Today's Max Pull" mode
  Future<ValidationResult> validateTodaysMaxPullRequirement(
    EnduranceProfileEntity profile,
    String userId,
    String deviceId,
    String deviceName,
  ) async {
    if (profile.powerMode != PowerMode.percentTodaysMaxPull) {
      return const ValidationResult(true, null);
    }
    
    try {
      // Get all sessions for this device
      final sessionsResult = await ref.read(maxPullSessionRepositoryProvider)
          .getMaxPullSessionsByDevice(userId, deviceId);
      
      return sessionsResult.fold(
        (failure) => ValidationResult(false, 'Failed to check today\'s data: ${failure.message}'),
        (sessions) {
          // Filter sessions from today
          final today = DateTime.now();
          final todayStart = DateTime(today.year, today.month, today.day);
          final todayEnd = todayStart.add(const Duration(days: 1));
          
          final todaySessions = sessions.where((session) {
            return session.createdAt.isAfter(todayStart) && 
                   session.createdAt.isBefore(todayEnd);
          }).toList();
          
          if (todaySessions.isEmpty) {
            return ValidationResult(false, 'Complete a max pull session with $deviceName today before using "% Today\'s Max Pull" mode.');
          }
          
          // Check if today's sessions have valid data for target hands
          final hasValidTodayData = hasValidTodayDataForTargetHands(todaySessions, profile.targetHands);
          if (!hasValidTodayData) {
            final handDescription = getTargetHandsDescription(profile.targetHands);
            return ValidationResult(false, 'Complete a valid $handDescription max pull session with $deviceName today (minimum 3kg required).');
          }
          
          return const ValidationResult(true, null);
        },
      );
    } catch (e) {
      return ValidationResult(false, 'Error checking today\'s max pull data: $e');
    }
  }

  /// Get custom error message based on power mode and validation failure
  String getCustomErrorMessage(PowerMode powerMode, String deviceName, String originalError) {
    switch (powerMode) {
      case PowerMode.percentTodaysMaxPull:
        // Special message for today's max pull - most common failure scenario
        if (originalError.toLowerCase().contains('today')) {
          return 'Complete a max pull session with $deviceName today before starting endurance training.';
        }
        return 'Complete a max pull session with $deviceName today to use "% Today\'s Max Pull" mode.';
        
      case PowerMode.percentMaxPull:
      case PowerMode.percentAverageMaxPull:
        return 'Complete at least one max pull session with $deviceName before using percentage-based targets.';
        
      case PowerMode.manual:
        return originalError; // Shouldn't happen for manual mode
    }
  }

  /// Check if today's sessions have valid data for target hands
  bool hasValidTodayDataForTargetHands(List<MaxPullSessionEntity> todaySessions, TargetHands targetHands) {
    const double minValidValue = 3.0;
    
    switch (targetHands) {
      case TargetHands.left:
        return todaySessions.any((session) => session.maxPullLeft >= minValidValue);
      case TargetHands.right:
        return todaySessions.any((session) => session.maxPullRight >= minValidValue);
      case TargetHands.both:
        return todaySessions.any((session) => 
          session.maxPullLeft >= minValidValue && session.maxPullRight >= minValidValue);
    }
  }

  /// Get description for target hands
  String getTargetHandsDescription(TargetHands targetHands) {
    switch (targetHands) {
      case TargetHands.left:
        return 'left-hand';
      case TargetHands.right:
        return 'right-hand';
      case TargetHands.both:
        return 'both-hands';
    }
  }

  /// Determine if validation error can be resolved with actionable dialog (guided max pull session)
  bool shouldShowActionableDialog(EnduranceProfileEntity profile, String errorMessage) {
    // Show actionable dialog for percentage modes that fail due to lack of data
    switch (profile.powerMode) {
      case PowerMode.percentTodaysMaxPull:
        // Always actionable - user can complete today's session
        return true;
        
      case PowerMode.percentMaxPull:
      case PowerMode.percentAverageMaxPull:
        // Actionable if the failure is due to lack of historical data
        // Check if error indicates no sessions at all
        return errorMessage.toLowerCase().contains('no max pull sessions') ||
               errorMessage.toLowerCase().contains('complete at least one max pull session') ||
               (errorMessage.toLowerCase().contains('no valid') && 
                errorMessage.toLowerCase().contains('data'));
               
      case PowerMode.manual:
        // Manual mode failures are not actionable with max pull session
        return false;
    }
  }
}

/// Provider for the endurance training validation service
final enduranceTrainingValidationServiceProvider = Provider<EnduranceTrainingValidationService>((ref) {
  return EnduranceTrainingValidationService(ref);
});

/// Simple validation result class
class ValidationResult {
  final bool isValid;
  final String? errorMessage;
  
  const ValidationResult(this.isValid, this.errorMessage);
}