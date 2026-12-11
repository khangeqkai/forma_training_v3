import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';

class DeleteRepetitionsDialog extends StatelessWidget {
  final int count;

  const DeleteRepetitionsDialog({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      child: Padding(
        padding: const EdgeInsets.all(
            AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Warning Icon
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.error.withValues(alpha: AppOpacity.x20),
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.delete_outline,
                color: colorScheme.error,
                size: AppIconSizes.lg,
              ),
            ),

            const SizedBox(
                height: AppSpacing.lg),

            // Title
            Text(
              TrainStrings.deleteRepetitions(count),
              style:
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(
                height: AppSpacing.md),

            // Description
            Text(
              TrainStrings.deleteRepetitionsMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(
                height: AppSpacing.lg),

            // Action buttons
            Row(
              children: [
                // Cancel button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                    ),
                    child: const Text(TrainStrings.cancel),
                  ),
                ),

                const SizedBox(
                    width: AppSpacing.md),

                // Delete button
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                    ),
                    child: const Text(TrainStrings.delete),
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
