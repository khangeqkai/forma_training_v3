import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../train/domain/entities/repetition_entity.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';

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
        padding: const EdgeInsets.all(
            AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DialogIconBadge(Icons.fitness_center),
            const SizedBox(
                height: AppSpacing.lg),
            Text(
              TrainStrings.maxPullRequired,
              style:
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
                height: AppSpacing.md),
            Text(
              _requirementMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
                height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      side: BorderSide(
                        color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                      ),
                    ),
                    child: Text(
                      TrainStrings.cancel,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: AppFontWeight.emphasis,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                    width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                    ),
                    child: const Text(
                      TrainStrings.measureNow,
                      style: TextStyle(
                        fontWeight: AppFontWeight.emphasis,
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
