import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

/// Replaces the chart when a playground or max pull session could not start.
class TrainingStartErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const TrainingStartErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            color: colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
          ),
          SizedBox(height: gap),
          Text(
            TrainStrings.couldntStart,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: gap),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
            ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(onPressed: onBack, child: const Text(TrainStrings.back)),
              SizedBox(width: gap),
              FilledButton(
                  onPressed: onRetry, child: const Text(TrainStrings.tryAgain)),
            ],
          ),
        ],
      ),
    );
  }
}
