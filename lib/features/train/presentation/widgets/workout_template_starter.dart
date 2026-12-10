import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../train_strings.dart';

/// The Train tab with no workouts yet: the built-in templates, each opening
/// the editor filled in, and a way to start from nothing.
class WorkoutTemplateStarter extends StatelessWidget {
  const WorkoutTemplateStarter({
    super.key,
    required this.onPick,
    required this.onBuildYourOwn,
  });

  final void Function(TrainingTemplateEntity template) onPick;
  final VoidCallback onBuildYourOwn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          TrainStrings.noWorkoutsYet,
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: gap),
        Text(
          TrainStrings.startFromTemplate,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
          ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        for (final template in TrainingTemplateEntity.getAllTemplates()) ...[
          _TemplateTile(template: template, onTap: () => onPick(template)),
          SizedBox(height: gap),
        ],
        SizedBox(height: gap),
        OutlinedButton(
          onPressed: onBuildYourOwn,
          child: const Text(TrainStrings.buildYourOwn),
        ),
      ],
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template, required this.onTap});

  final TrainingTemplateEntity template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final sets = template.generateSets();
    final reps = sets.fold<int>(0, (sum, set) => sum + set.workRepCount);
    final seconds =
        sets.fold<int>(0, (sum, set) => sum + set.totalDurationSeconds);

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  TrainStrings.templateSummary(
                    sets.length,
                    reps,
                    RepetitionFormatService.formatTotalDuration(seconds),
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    color:
                        colorScheme.primary.withValues(alpha: AppOpacity.x80),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
            size: AppIconSizes.md,
          ),
        ],
      ),
    );
  }
}
