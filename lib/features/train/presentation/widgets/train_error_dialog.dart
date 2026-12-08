import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/glass_panel.dart';

/// Glass dialog for a failure the user must know about.
///
/// Pops `true` when the primary action is chosen and `false` for the
/// secondary action. Without [primaryLabel] only the secondary button shows.
class TrainErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String secondaryLabel;
  final String? primaryLabel;

  const TrainErrorDialog({
    super.key,
    required this.title,
    required this.message,
    this.secondaryLabel = 'Back',
    this.primaryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final fontScale = ResponsiveUtils.responsiveFontScale(context);
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    return GlassDialog(
      maxWidth: 450,
      maxHeight: MediaQuery.of(context).size.height * 0.6,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: colorScheme.error,
              size: ResponsiveUtils.responsiveIconSize(context, 32),
            ),
            SizedBox(height: gap),
            Text(
              title,
              style: textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: GridTypography.size20 * fontScale,
                height: GridTypography.height20,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: gap),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.8),
                fontSize: GridTypography.size14 * fontScale,
                height: GridTypography.height14,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.lg)),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(secondaryLabel),
                  ),
                ),
                if (primaryLabel != null) ...[
                  SizedBox(width: gap),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(primaryLabel!),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the saved max pull could not be read (outage), as opposed to
/// [MaxPullRequiredDialog], which means there really is none.
class MaxPullLoadFailedDialog extends StatelessWidget {
  final String deviceName;

  const MaxPullLoadFailedDialog({super.key, required this.deviceName});

  @override
  Widget build(BuildContext context) {
    return TrainErrorDialog(
      title: 'Couldn\'t load your max pull',
      message: 'Your max pull on $deviceName is saved, but we couldn\'t reach '
          'the server to read it. Check your connection, then try again.',
      primaryLabel: 'Try again',
    );
  }
}
