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
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.list_alt_rounded,
                  color: colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Expanded(
                  child: Text(
                    TrainStrings.trainingTemplates,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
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
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            Text(
              TrainStrings.chooseTemplate,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
              ),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Template cards
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: templates.map((template) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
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
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.lg),
        ),
        child: Container(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x05),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.lg),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                  ),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Template parameters
              Wrap(
                spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                children: [
                  _buildParameter(context, 'Load', '${template.loadPercentage.toInt()}%'),
                  _buildParameter(context, TrainStrings.holdWheel, '${template.hangDurationSeconds}s'),
                  _buildParameter(context, 'Rest', '${template.restBetweenRepsSeconds}s'),
                  _buildParameter(context, 'Reps', '${template.repsPerSet}'),
                  _buildParameter(context, 'Sets', '${template.sets}'),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Tip
              Text(
                template.tip,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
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
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      ),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
