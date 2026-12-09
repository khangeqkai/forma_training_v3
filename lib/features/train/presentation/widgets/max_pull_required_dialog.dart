import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../train/domain/entities/repetition_entity.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';

class MaxPullRequiredDialog extends StatelessWidget {
  final String deviceName;
  final TargetPowerMode targetPowerMode;

  const MaxPullRequiredDialog({
    super.key,
    required this.deviceName,
    required this.targetPowerMode,
  });

  String get _requirementMessage {
    switch (targetPowerMode) {
      case TargetPowerMode.percentMaxPull:
        return 'You need to complete one max pull session with "$deviceName" to use percentage-based targets.';
      case TargetPowerMode.percentTodaysMaxPull:
        return 'You need to complete one max pull session with "$deviceName" today to use today\'s max pull percentage.';
      case TargetPowerMode.manual:
        return 'This training uses manual targets. No max pull required.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      maxHeight: MediaQuery.of(context).size.height * 0.6,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    AppColors.accent.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.fitness_center,
                color: colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.lg)),
            Text(
              TrainStrings.maxPullRequired,
              style:
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.md)),
            Text(
              _requirementMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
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
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md),
                      ),
                      side: BorderSide(
                        color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                      ),
                    ),
                    child: Text(
                      TrainStrings.cancel,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                    width: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md),
                      ),
                    ),
                    child: const Text(
                      TrainStrings.measureNow,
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
