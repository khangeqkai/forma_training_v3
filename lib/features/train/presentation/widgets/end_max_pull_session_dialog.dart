import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

class EndMaxPullSessionDialog extends StatelessWidget {
  const EndMaxPullSessionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stop Icon
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x30),
                    colorScheme.error.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.stop_circle_outlined,
                color: colorScheme.error,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Title
            Text(
              TrainStrings.endSession,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Content
            Text(
              TrainStrings.endMaxPullMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Action Buttons
            Row(
              children: [
                // No Button - Material 3 Outlined Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(TrainStrings.no),
                  ),
                ),
                
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Yes Button - Material 3 Filled Button with error color
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    ),
                    child: const Text(TrainStrings.end),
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