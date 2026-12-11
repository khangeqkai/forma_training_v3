import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class CommonUIBuilders {
  static Widget buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timeline,
            size: AppIconSizes.xxl,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
          ),
          const SizedBox(
              height:
                  AppSpacing.md),
          Text(
            AnalyticsStrings.noTemporalDataAvailable2,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(
              height:
                  AppSpacing.sm),
          Text(
            AnalyticsStrings.completeATrainingSessionWithHigh,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textTertiary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Widget buildError(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: AppIconSizes.xxl,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(
              height:
                  AppSpacing.md),
          Text(
            AnalyticsStrings.errorLoadingData,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
          ),
          const SizedBox(
              height:
                  AppSpacing.sm),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static String formatSessionDateTime(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    final day = dateTime.day.toString().padLeft(2, '0');
    final month = months[dateTime.month - 1];
    final year = dateTime.year;

    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$month $day, $year at $hour:$minute';
  }
}