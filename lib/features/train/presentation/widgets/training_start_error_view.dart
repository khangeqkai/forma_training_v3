import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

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
            size: ResponsiveUtils.responsiveIconSize(context, 48),
          ),
          SizedBox(height: gap),
          Text(
            'Couldn\'t start',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: GridTypography.size20 *
                  ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height20,
            ),
          ),
          SizedBox(height: gap),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.8),
              fontSize: GridTypography.size14 *
                  ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height14,
            ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(onPressed: onBack, child: const Text('Back')),
              SizedBox(width: gap),
              FilledButton(
                  onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ],
      ),
    );
  }
}
