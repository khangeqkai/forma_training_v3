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
            // Generate specific error message based on what data exists today
            final errorMessage = getTodaysMaxPullErrorMessage(
              todaySessions,
              profile.targetHands,
              deviceName,
            );
            return ValidationResult(false, errorMessage);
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
        // For Today's Max Pull, the original error from device validation is already specific
        // Just ensure it mentions "today" if not already present
        if (!originalError.toLowerCase().contains('today')) {
          // Add "today" context to the error message
          return originalError.replaceAll(
            'Please complete',
            'Please complete today'
          ).replaceAll(
            'Complete a',
            'Complete today a'
          );
        }
        return originalError;
        
      case PowerMode.percentMaxPull:
      case PowerMode.percentAverageMaxPull:
        // For historical percentage modes, use the specific error from validation
        // The device_hand_validation_service already provides detailed messages
        return originalError;
        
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
  
  /// Generate specific error message for Today's Max Pull mode based on what data exists
  String getTodaysMaxPullErrorMessage(
    List<MaxPullSessionEntity> todaySessions,
    TargetHands targetHands,
    String deviceName,
  ) {
    const double minValidValue = 3.0;
    
    // Check what data exists today
    final hasLeftToday = todaySessions.any((s) => s.maxPullLeft >= minValidValue);
    final hasRightToday = todaySessions.any((s) => s.maxPullRight >= minValidValue);
    final hasBothToday = todaySessions.any((s) => 
      s.maxPullLeft >= minValidValue && s.maxPullRight >= minValidValue);
    
    switch (targetHands) {
      case TargetHands.left:
        if (hasRightToday && !hasLeftToday) {
          return 'You have right-hand data for $deviceName today, but need left-hand data. Complete a left-hand max pull session (minimum ${minValidValue.toStringAsFixed(0)}kg required).';
        } else if (hasBothToday && todaySessions.any((s) => s.maxPullLeft < minValidValue)) {
          return 'Your left-hand measurement for $deviceName today is below ${minValidValue.toStringAsFixed(0)}kg. Complete a valid left-hand max pull session.';
        }
        return 'Complete a valid left-hand max pull session with $deviceName today (minimum ${minValidValue.toStringAsFixed(0)}kg required).';
        
      case TargetHands.right:
        if (hasLeftToday && !hasRightToday) {
          return 'You have left-hand data for $deviceName today, but need right-hand data. Complete a right-hand max pull session (minimum ${minValidValue.toStringAsFixed(0)}kg required).';
        } else if (hasBothToday && todaySessions.any((s) => s.maxPullRight < minValidValue)) {
          return 'Your right-hand measurement for $deviceName today is below ${minValidValue.toStringAsFixed(0)}kg. Complete a valid right-hand max pull session.';
        }
        return 'Complete a valid right-hand max pull session with $deviceName today (minimum ${minValidValue.toStringAsFixed(0)}kg required).';
        
      case TargetHands.both:
        if (hasLeftToday && !hasRightToday) {
          return 'You have only left-hand data for $deviceName today. Complete a right-hand max pull session to enable both-hands training (minimum ${minValidValue.toStringAsFixed(0)}kg per hand).';
        } else if (hasRightToday && !hasLeftToday) {
          return 'You have only right-hand data for $deviceName today. Complete a left-hand max pull session to enable both-hands training (minimum ${minValidValue.toStringAsFixed(0)}kg per hand).';
        } else if ((hasLeftToday || hasRightToday) && !hasBothToday) {
          // Has separate sessions but no single session with both hands valid
          return 'You have separate hand measurements for $deviceName today, but need both hands valid in a single session. Complete a max pull session with both hands (minimum ${minValidValue.toStringAsFixed(0)}kg per hand).';
        } else if (todaySessions.any((s) => s.maxPullLeft < minValidValue || s.maxPullRight < minValidValue)) {
          // Has data but one hand is below threshold
          final weakHand = todaySessions.any((s) => s.maxPullLeft < minValidValue) ? 'left' : 'right';
          return 'Your $weakHand-hand measurement for $deviceName today is below ${minValidValue.toStringAsFixed(0)}kg. Complete a valid both-hands max pull session.';
        }
        return 'Complete a valid both-hands max pull session with $deviceName today (minimum ${minValidValue.toStringAsFixed(0)}kg per hand).';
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
        // Actionable if the failure is due to lack of any data OR missing specific hand data
        final lowerError = errorMessage.toLowerCase();
        return lowerError.contains('no max pull sessions') ||
               lowerError.contains('complete at least one max pull session') ||
               lowerError.contains('complete a left-hand max pull session') ||
               lowerError.contains('complete a right-hand max pull session') ||
               lowerError.contains('complete a max pull session with both hands') ||
               lowerError.contains('has left-hand data only') ||
               lowerError.contains('has right-hand data only') ||
               lowerError.contains('has only left-hand data') ||
               lowerError.contains('has only right-hand data') ||
               (lowerError.contains('no valid') && lowerError.contains('data'));
               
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