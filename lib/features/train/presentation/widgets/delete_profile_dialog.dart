import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/glass_panel.dart';

/// Asks before a training profile is deleted; pops true to delete.
class DeleteProfileDialog extends StatelessWidget {
  final String profileName;

  const DeleteProfileDialog({super.key, required this.profileName});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      maxWidth: 450,
      maxHeight: MediaQuery.of(context).size.height * 0.6,
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.error.withValues(alpha: 0.2),
                    colorScheme.errorContainer.withValues(alpha: 0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.error,
                size: ResponsiveUtils.responsiveIconSize(context, 32),
              ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            Text(
              'Delete Profile',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              'Are you sure you want to delete "$profileName"? This action cannot be undone.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.8),
                fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                      side: BorderSide(
                        color: colorScheme.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                    ),
                    child: const Text(
                      'Delete',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
