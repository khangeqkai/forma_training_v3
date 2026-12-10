import '../entities/calibration_entity.dart';
import '../../core/ble_constants.dart';

/// Domain service that handles UI-related business logic for calibration workflow.
/// Extracts button state determination, color calculation, and action routing logic
/// from the presentation layer to maintain clean architecture.
class CalibrationUIService {
  /// Determines if the calibration action button should be enabled
  /// based on current calibration state and connection status.
  bool shouldEnableActionButton(CalibrationEntity calibrationState) {
    if (!calibrationState.isConnected) return false;
    if (calibrationState.isProcessing) return false;
    if (calibrationState.canStartTare) return true;
    if (calibrationState.canStartCalibration) return true;
    if (calibrationState.hasError) return true;
    if (calibrationState.isCompleted) {
      return true; // Allow new calibration after completion
    }
    return false;
  }

  /// Determines the appropriate button color based on calibration state.
  /// Returns null to use default theme color for normal states.
  CalibrationButtonColor getButtonColorType(CalibrationEntity calibrationState) {
    if (calibrationState.hasError) {
      return CalibrationButtonColor.error;
    }
    if (calibrationState.isCompleted) {
      return CalibrationButtonColor.success;
    }
    return CalibrationButtonColor.primary; // Use default theme color
  }

  /// Determines the appropriate action to take when the calibration button is pressed
  /// based on current calibration state.
  CalibrationAction getNextAction(CalibrationEntity calibrationState) {
    if (!calibrationState.isConnected) {
      return CalibrationAction.initialize;
    } else if (calibrationState.canStartTare) {
      return CalibrationAction.startTare;
    } else if (calibrationState.canStartCalibration) {
      return CalibrationAction.startCalibration;
    } else if (calibrationState.hasError || calibrationState.isCompleted) {
      return CalibrationAction.retry;
    }
    return CalibrationAction.none;
  }

  /// Parses the text of the weight field; null when it is not a number.
  double? parseWeight(String text) => double.tryParse(text.trim());

  /// Validates if the provided weight is within acceptable calibration range.
  /// Returns validation result with appropriate error message if invalid.
  CalibrationWeightValidation validateWeight(double? weight) {
    if (weight == null) {
      return const CalibrationWeightValidation(
        isValid: false,
        errorMessage: 'Please enter a valid weight',
      );
    }

    const double minWeight = BleConstants.calibrationMinWeight;
    const double maxWeight = BleConstants.calibrationMaxWeight;

    if (weight < minWeight || weight > maxWeight) {
      return const CalibrationWeightValidation(
        isValid: false,
        errorMessage: 'Weight must be between ${minWeight}kg and ${maxWeight}kg',
      );
    }

    return const CalibrationWeightValidation(
      isValid: true,
      errorMessage: null,
    );
  }
}

/// Enum representing different button color states for calibration UI
enum CalibrationButtonColor {
  primary,
  error,
  success,
}

/// Enum representing different actions that can be taken during calibration
enum CalibrationAction {
  none,
  initialize,
  startTare,
  startCalibration,
  retry,
}

/// Data class for weight validation results
class CalibrationWeightValidation {
  final bool isValid;
  final String? errorMessage;

  const CalibrationWeightValidation({
    required this.isValid,
    this.errorMessage,
  });
}