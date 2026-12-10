import 'package:flutter/material.dart';
import 'glass_panel.dart';
import '../theme/app_theme.dart';

class GlassmorphicDialogWidget extends StatelessWidget {
  final Widget icon;
  final String title;
  final String message;
  final List<Widget> actions;
  /// False also blocks system and browser back: a dialog that must be
  /// answered only closes through its actions.
  final bool barrierDismissible;
  final double maxWidth;

  const GlassmorphicDialogWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.barrierDismissible = true,
    this.maxWidth = 420,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: barrierDismissible,
      child: GlassDialog(
      maxWidth: maxWidth,
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            ...actions,
          ],
        ),
      ),
    ),
    );
  }

  static Widget createActionRow(BuildContext context, List<Widget> buttons) {
    return Row(
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          if (i > 0)
            SizedBox(
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }
}
