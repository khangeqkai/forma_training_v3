import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../train_strings.dart';

/// Asks before throwing work away. Resolves to true only on Discard.
///
/// [title] and [message] default to the generic unsaved-changes copy; a page
/// that knows what would be lost (a max pull's peaks) names it instead.
class DiscardConfirmationDialog extends StatelessWidget {
  const DiscardConfirmationDialog({
    super.key,
    this.title = TrainStrings.discardChanges,
    this.message = TrainStrings.unsavedChangesMessage,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final buttonPadding = EdgeInsets.symmetric(
      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
    );

    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(
        Icons.warning_amber_rounded,
        tone: NotificationTone.warning,
      ),
      title: title,
      message: message,
      actions: [
        GlassmorphicDialogWidget.createActionRow(context, [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(padding: buttonPadding),
            child: const Text(TrainStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              padding: buttonPadding,
            ),
            child: const Text(TrainStrings.discard),
          ),
        ]),
      ],
    );
  }
}
