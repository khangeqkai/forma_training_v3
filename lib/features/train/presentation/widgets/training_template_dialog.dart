import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';

class TrainingTemplateDialog extends StatelessWidget {
  const TrainingTemplateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final templates = TrainingTemplateEntity.getAllTemplates();

    return GlassDialog(
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.list_alt_rounded,
                  color: colorScheme.primary,
                  size: AppIconSizes.md,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    TrainStrings.trainingTemplates,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Text(
              TrainStrings.chooseTemplate,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Template cards
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: templates.map((template) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.md,
                      ),
                      child: _TemplateCard(
                        template: template,
                        onTap: () => Navigator.of(context).pop(template),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final TrainingTemplateEntity template;
  final VoidCallback onTap;

  const _TemplateCard({
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          AppBorderRadius.lg,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x05),
            borderRadius: BorderRadius.circular(
              AppBorderRadius.lg,
            ),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Template name
              Row(
                children: [
                  Expanded(
                    child: Text(
                      template.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    size: AppIconSizes.sm,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              // Template parameters
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  _buildParameter(context, 'Load', '${template.loadPercentage.toInt()}%'),
                  _buildParameter(context, TrainStrings.holdWheel, '${template.hangDurationSeconds}s'),
                  _buildParameter(context, 'Rest', '${template.restBetweenRepsSeconds}s'),
                  _buildParameter(context, 'Reps', '${template.repsPerSet}'),
                  _buildParameter(context, 'Sets', '${template.sets}'),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              // Tip
              Text(
                template.tip,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParameter(BuildContext context, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          AppBorderRadius.sm,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: AppFontWeight.emphasis,
            ),
          ),
        ],
      ),
    );
  }
}
