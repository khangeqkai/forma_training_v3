import 'package:flutter/material.dart';
import '../../../../core/theme/responsive_helpers.dart';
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
      height: ResponsiveUtils.responsiveSpacing(context, 48),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 12),
            ),
            onTap: isEnabled
                ? () => _handleButtonPress(controller, calibrationState, uiService)
                : null,
            child: Center(
              child: calibrationState.isProcessing
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: ResponsiveUtils.responsiveIconSize(context, 16),
                          height: ResponsiveUtils.responsiveIconSize(context, 16),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                        Text(
                          buttonText,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                     ResponsiveUtils.responsiveFontScale(context),
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      buttonText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                 ResponsiveUtils.responsiveFontScale(context),
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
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