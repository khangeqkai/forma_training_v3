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
        padding: const EdgeInsets.all(
            AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(
                height:
                    AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
                height:
                    AppSpacing.md),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
                height:
                    AppSpacing.lg),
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
            const SizedBox(
                width:
                    AppSpacing.md),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }
}
