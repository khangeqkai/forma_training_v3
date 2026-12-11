import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';

/// A Home chart that failed to load: says why and offers Retry.
class ChartLoadError extends StatelessWidget {
  const ChartLoadError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  /// Why the chart could not load, as the controller reported it.
  final String error;
  final VoidCallback onRetry;

  /// The reason can be a long exception text; the chart box is small.
  static const int _reasonMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color: colorScheme.error,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.errorLoadingChart,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
            ),
            textAlign: TextAlign.center,
            maxLines: _reasonMaxLines,
            overflow: TextOverflow.ellipsis,
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}
