import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/notification_tone.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../profile_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Warns that signing out deletes changes that have not uploaded yet.
///
/// Resolves to true only when the user chooses "Sign out anyway"; cancel,
/// tapping outside and system back resolve to false.
class UnsyncedChangesDialog extends StatelessWidget {
  const UnsyncedChangesDialog({super.key, required this.count});

  final int count;

  static Future<bool> show(BuildContext context, {required int count}) async {
    final signOut = await showGlassDialog<bool>(
      context: context,
      builder: (_) => UnsyncedChangesDialog(count: count),
    );
    return signOut ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final buttonPadding = EdgeInsets.symmetric(
      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
    );

    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(Icons.cloud_off_outlined,
          tone: NotificationTone.warning),
      title: ProfileStrings.unsyncedChangesTitle,
      message: ProfileStrings.unsyncedChangesMessage(count),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: FilledButton.styleFrom(padding: buttonPadding),
            child: const Text(AppStrings.cancel),
          ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              padding: buttonPadding,
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text(ProfileStrings.signOutAnyway),
          ),
        ),
      ],
    );
  }
}
