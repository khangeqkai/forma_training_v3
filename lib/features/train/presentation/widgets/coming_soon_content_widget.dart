import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/responsive_helpers.dart';

class ComingSoonContentWidget extends StatelessWidget {
  final String trainingType;

  const ComingSoonContentWidget({
    super.key,
    required this.trainingType,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Training type icon
          Icon(
            _getTrainingIcon(trainingType),
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.comingSoonLarge),
            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.disabled),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Training type title
          Text(
            _getTrainingTitle(trainingType),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Description
          Text(
            _getTrainingDescription(trainingType),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: AppOpacity.secondary),
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

          // Coming soon message
          Text(
            AppStrings.comingSoon,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: AppOpacity.muted),
                ),
          ),
        ],
      ),
    );
  }

  String _getTrainingTitle(String trainingType) {
    return TrainingStrings.titles[trainingType] ?? AppStrings.training;
  }

  String _getTrainingDescription(String trainingType) {
    return TrainingStrings.descriptions[trainingType] ?? AppStrings.trainingSessionDescription;
  }

  IconData _getTrainingIcon(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return Icons.accessibility_new;
      case 'max_pull':
        return Icons.timeline;
      case 'protocols':
        return Icons.repeat;
      case 'acceleration':
        return Icons.bolt;
      case 'power_lock':
        return Icons.lock;
      case 'power':
        return Icons.flash_on;
      case 'endurance':
        return Icons.timer;
      default:
        return Icons.fitness_center;
    }
  }
}