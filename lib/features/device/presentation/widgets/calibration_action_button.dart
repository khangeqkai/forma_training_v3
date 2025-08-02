import 'package:flutter/material.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../domain/services/calibration_ui_service.dart';
import '../controllers/calibration_controller.dart';

class CalibrationActionButton extends StatelessWidget {
  final CalibrationEntity calibrationState;
  final CalibrationController controller;
  final VoidCallback onInitializeCalibration;

  const CalibrationActionButton({
    super.key,
    required this.calibrationState,
    required this.controller,
    required this.onInitializeCalibration,
  });

  @override
  Widget build(BuildContext context) {
    final uiService = CalibrationUIService();
    final buttonText = calibrationState.nextActionText;
    final isEnabled = uiService.shouldEnableActionButton(calibrationState);

    return SizedBox(
      width: double.infinity,
      height: AppComponentHeights.buttonMedium,
      child: ElevatedButton(
        onPressed: isEnabled
            ? () => _handleButtonPress(controller, calibrationState, uiService)
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getButtonColor(context, calibrationState, uiService),
        ),
        child: calibrationState.isProcessing
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: AppIconSizes.small,
                    height: AppIconSizes.small,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(buttonText),
                ],
              )
            : Text(buttonText),
      ),
    );
  }

  Color? _getButtonColor(BuildContext context, CalibrationEntity calibrationState, CalibrationUIService uiService) {
    final colorType = uiService.getButtonColorType(calibrationState);
    
    switch (colorType) {
      case CalibrationButtonColor.error:
        return Theme.of(context).colorScheme.secondary;
      case CalibrationButtonColor.success:
        return Theme.of(context).colorScheme.primary;
      case CalibrationButtonColor.primary:
        return null; // Use default theme color
    }
  }

  void _handleButtonPress(CalibrationController controller, CalibrationEntity calibrationState, CalibrationUIService uiService) async {
    final action = uiService.getNextAction(calibrationState);
    
    switch (action) {
      case CalibrationAction.initialize:
        onInitializeCalibration();
        break;
      case CalibrationAction.startTare:
        await controller.startTare();
        break;
      case CalibrationAction.startCalibration:
        await controller.startCalibration();
        break;
      case CalibrationAction.retry:
        await controller.retryCalibration();
        break;
      case CalibrationAction.none:
        // No action needed
        break;
    }
  }
}