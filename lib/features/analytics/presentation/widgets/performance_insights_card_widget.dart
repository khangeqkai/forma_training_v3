import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/training_insights_entity.dart';

/// Performance Insights Card showing best/worst reps
class PerformanceInsightsCardWidget extends ConsumerWidget {
  final TrainingInsightsEntity insights;

  const PerformanceInsightsCardWidget({
    super.key,
    required this.insights,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Performance Insights',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Best Rep
              if (insights.bestRep != null)
                _buildInsightRow(
                  context,
                  icon: Icons.star_outline,
                  title: 'Best Rep',
                  value: insights.bestRepDisplayText ?? '',
                  subtitle:
                      '${insights.bestRep!.formattedDuration} • ${insights.bestRep!.formattedAvgForce}',
                  trailing: '⭐',
                ),

              if (insights.bestRep != null)
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

              // Challenging Rep
              if (insights.mostChallengingRep != null)
                _buildInsightRow(
                  context,
                  icon: Icons.flag_outlined,
                  title: 'Challenging Rep',
                  value: insights.challengingRepDisplayText ?? '',
                  subtitle:
                      '${insights.mostChallengingRep!.formattedDuration} • ${insights.mostChallengingRep!.formattedAvgForce}',
                  trailing: '🎯',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required String trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          size: ResponsiveUtils.responsiveIconSize(context, 20),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    ),
              ),
              const SizedBox(height: 4),

              // Value
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),

              // Subtitle
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    ),
              ),
            ],
          ),
        ),

        // Trailing emoji/icon
        Text(
          trailing,
          style: TextStyle(
            fontSize: 24 * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ],
    );
  }
}
