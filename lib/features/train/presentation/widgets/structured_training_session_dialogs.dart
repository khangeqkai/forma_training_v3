import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../training_session_strings.dart';

/// Blocks the session when the training device drops. "Exit Session" closes
/// the dialog and calls [onExitSession]; "Connect Device" opens device pairing
/// and then calls [onConnectFinished].
///
/// The callbacks get no context: the dialog's own context is gone once it has
/// closed, so the page navigates with its own.
void showStructuredDeviceDisconnectedDialog({
  required BuildContext context,
  required Future<void> Function() onExitSession,
  required VoidCallback onConnectFinished,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => GlassmorphicDialogWidget(
      barrierDismissible: false,
      icon: GlassmorphicDialogWidget.createIconContainer(
        context,
        Icons.bluetooth_disabled,
        isError: true,
      ),
      title: TrainingSessionStrings.deviceDisconnectedTitle,
      message: TrainingSessionStrings.deviceDisconnectedMessage,
      actions: [
        GlassmorphicDialogWidget.createActionRow(
          context,
          [
            OutlinedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog
                await onExitSession();
              },
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                ),
              ),
              child: const Text(TrainingSessionStrings.exitSession),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog
                // Show device pairing dialog
                await showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const DevicePairingDialog(),
                );
                // After returning from device pairing, check if device is connected
                onConnectFinished();
              },
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                ),
              ),
              child: const Text(TrainingSessionStrings.connectDevice),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Shown when the app stayed in the background for more than 10 minutes.
/// "Continue" closes the dialog and calls [onContinue].
void showStructuredSessionTimeoutDialog({
  required BuildContext context,
  required Future<void> Function() onContinue,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => GlassmorphicDialogWidget(
      barrierDismissible: false,
      icon: GlassmorphicDialogWidget.createIconContainer(
        context,
        Icons.timer_off,
        isError: true,
      ),
      title: TrainingSessionStrings.sessionTimedOutTitle,
      message: TrainingSessionStrings.sessionTimedOutMessage,
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog
              await onContinue();
            },
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
            ),
            child: const Text(TrainingSessionStrings.continueLabel),
          ),
        ),
      ],
    ),
  );
}
