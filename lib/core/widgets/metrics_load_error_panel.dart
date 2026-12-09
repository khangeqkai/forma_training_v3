import 'package:flutter/material.dart';
import '../constants/app_strings.dart';
import '../theme/app_theme.dart';

/// Blocking panel shown on the session-save screens when the user's climbing
/// metrics (bodyweight) genuinely failed to load. We never render the save form
/// with a fabricated weight — NO-FALLBACK policy — so the form is replaced by
/// this retry panel until a real load succeeds.
class MetricsLoadErrorPanel extends StatelessWidget {
  final VoidCallback onRetry;

  const MetricsLoadErrorPanel({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final onBackground = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal:
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: onBackground,
            size: ResponsiveUtils.responsiveIconSize(
                context, AppIconSizes.xxxl),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            AppStrings.bodyweightLoadFailedTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: onBackground,
                  fontWeight: FontWeight.w700,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            AppStrings.bodyweightLoadFailedMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: onBackground.withValues(alpha: AppOpacity.x70),
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}
