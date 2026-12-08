import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../../../core/widgets/glass_panel.dart';

class TrainingTemplateDialog extends StatelessWidget {
  const TrainingTemplateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final templates = TrainingTemplateEntity.getAllTemplates();

    return GlassDialog(
      maxWidth: 450,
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
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Expanded(
                  child: Text(
                    'Training Templates',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                          ResponsiveUtils.responsiveFontScale(context),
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
              'Choose a pre-configured training program',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                    ResponsiveUtils.responsiveFontScale(context),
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
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
        ),
        child: Container(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
            ),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.2),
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
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: colorScheme.primary.withValues(alpha: 0.5),
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.small),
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
                  _buildParameter(context, 'Hang', '${template.hangDurationSeconds}s'),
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
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                      ResponsiveUtils.responsiveFontScale(context),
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
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 11) *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 11) *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ],
      ),
    );
  }
}
