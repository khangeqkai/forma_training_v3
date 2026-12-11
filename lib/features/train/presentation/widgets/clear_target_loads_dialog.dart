import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/notification_tone.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../train_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Asks before the target type changes between kg and %: the targets
/// already set would mean something else, so they are cleared.
///
/// Resolves to true only when the user chooses to clear them.
class ClearTargetLoadsDialog extends StatelessWidget {
  const ClearTargetLoadsDialog({super.key, required this.toPercent});

  /// The new targets are a percent (the old ones were kg), or the reverse.
  final bool toPercent;

  static Future<bool> show(BuildContext context, {required bool toPercent}) async {
    final clear = await showGlassDialog<bool>(
      context: context,
      builder: (_) => ClearTargetLoadsDialog(toPercent: toPercent),
    );
    return clear ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final buttonPadding = EdgeInsets.symmetric(
      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
    );

    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(Icons.swap_horiz,
          tone: NotificationTone.warning),
      title: TrainStrings.clearTargetsTitle,
      message: TrainStrings.clearTargetsMessage(toPercent: toPercent),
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
            child: const Text(TrainStrings.clearTargets),
          ),
        ),
      ],
    );
  }
}
