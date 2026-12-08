import 'package:flutter/material.dart';
import '../theme/spacing.dart';
import '../theme/responsive_helpers.dart';
import 'glass_panel.dart';

class GlassmorphicDialogWidget extends StatelessWidget {
  final Widget icon;
  final String title;
  final String message;
  final List<Widget> actions;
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

    return GlassDialog(
      maxWidth: maxWidth,
      minHeight: 200,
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
                    fontWeight: FontWeight.bold,
                    fontSize:
                        (Theme.of(context).textTheme.headlineSmall?.fontSize ??
                                20) *
                            ResponsiveUtils.responsiveFontScale(context),
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.8),
                    fontSize:
                        (Theme.of(context).textTheme.bodyMedium?.fontSize ??
                                14) *
                            ResponsiveUtils.responsiveFontScale(context),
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
    );
  }

  static Widget createIconContainer(
    BuildContext context,
    IconData iconData, {
    Color? backgroundColor,
    Color? iconColor,
    bool isError = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isError
              ? [
                  colorScheme.errorContainer.withValues(alpha: 0.3),
                  colorScheme.error.withValues(alpha: 0.2),
                ]
              : [
                  colorScheme.primary.withValues(alpha: 0.2),
                  colorScheme.secondaryContainer.withValues(alpha: 0.2),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        iconData,
        color: isError ? colorScheme.error : colorScheme.primary,
        size: ResponsiveUtils.responsiveIconSize(context, 32),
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
