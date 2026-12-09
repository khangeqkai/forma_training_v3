import 'package:flutter/material.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../domain/services/calibration_ui_service.dart';
import '../../../../core/theme/app_theme.dart';

class CalibrationActionButton extends StatelessWidget {
  final CalibrationEntity calibrationState;
  final VoidCallback onInitializeCalibration;
  final Function(CalibrationAction) onActionPressed;

  const CalibrationActionButton({
    super.key,
    required this.calibrationState,
    required this.onInitializeCalibration,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final uiService = CalibrationUIService();
    final buttonText = calibrationState.nextActionText;
    final isEnabled = uiService.shouldEnableActionButton(calibrationState);

    return SizedBox(
      width: double.infinity,
      height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: AppOpacity.x10),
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
                ? () => _handleButtonPress(calibrationState, uiService)
                : null,
            child: Center(
              child: calibrationState.isProcessing
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                          height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        Text(
                          buttonText,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      buttonText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }


  void _handleButtonPress(CalibrationEntity calibrationState, CalibrationUIService uiService) {
    final action = uiService.getNextAction(calibrationState);
    
    switch (action) {
      case CalibrationAction.initialize:
        onInitializeCalibration();
        break;
      case CalibrationAction.startTare:
      case CalibrationAction.startCalibration:
      case CalibrationAction.retry:
        onActionPressed(action);
        break;
      case CalibrationAction.none:
        // No action needed
        break;
    }
  }
}