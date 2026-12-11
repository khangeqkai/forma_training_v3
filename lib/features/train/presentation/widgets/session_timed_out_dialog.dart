import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../training_session_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Shown when a session was paused longer than [pauseLimit] and cannot
/// resume. "Continue" closes the dialog and calls [onContinue], which opens
/// the save page.
///
/// [onContinue] gets no context: the dialog's own context is gone once it
/// has closed, so the page navigates with its own.
void showSessionTimedOutDialog({
  required BuildContext context,
  required Duration pauseLimit,
  required Future<void> Function() onContinue,
}) {
  showGlassDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => GlassmorphicDialogWidget(
      barrierDismissible: false,
      icon: const DialogIconBadge(Icons.timer_off,
          tone: NotificationTone.warning),
      title: TrainingSessionStrings.sessionTimedOutTitle,
      message:
          TrainingSessionStrings.sessionTimedOutMessage(pauseLimit.inMinutes),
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
