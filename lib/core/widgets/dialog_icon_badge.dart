import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The rounded icon badge at the top of a dialog, coloured by its [tone].
///
/// Use [NotificationTone.info] (white) unless the dialog reports a success,
/// warning or failure. [compact] is the smaller badge for option rows.
class DialogIconBadge extends StatelessWidget {
  const DialogIconBadge(
    this.icon, {
    this.tone = NotificationTone.info,
    this.compact = false,
    super.key,
  });

  final IconData icon;
  final NotificationTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = tone.color(Theme.of(context).colorScheme);
    final fillAlpha =
        tone == NotificationTone.info ? AppOpacity.x10 : AppOpacity.x15;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
          context, compact ? AppSpacing.sm : AppSpacing.md)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: fillAlpha),
        borderRadius: BorderRadius.circular(
            compact ? AppBorderRadius.md : AppBorderRadius.lg),
      ),
      child: Icon(
        icon,
        color: color,
        size: ResponsiveUtils.responsiveIconSize(
            context, compact ? AppIconSizes.md : AppIconSizes.lg),
      ),
    );
  }
}
