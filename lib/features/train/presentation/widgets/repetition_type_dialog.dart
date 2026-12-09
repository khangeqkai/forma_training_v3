import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';

class RepetitionTypeDialog extends StatelessWidget {
  const RepetitionTypeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Add Icon
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    AppColors.accent
                        .withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.add_circle_outline,
                color: colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.lg)),

            // Title
            Text(
              TrainStrings.addRepetition,
              style:
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
              textAlign: TextAlign.center,
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.md)),

            // Description
            Text(
              TrainStrings.selectRepetitionType,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                  ),
              textAlign: TextAlign.center,
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.lg)),

            // Left Button
            _RepetitionTypeButton(
              title: 'Left',
              description: 'Left hand repetition',
              icon: Icons.arrow_back,
              onTap: () =>
                  Navigator.of(context).pop(RepetitionType.left),
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.md)),

            // Right Button
            _RepetitionTypeButton(
              title: 'Right',
              description: 'Right hand repetition',
              icon: Icons.arrow_forward,
              onTap: () =>
                  Navigator.of(context).pop(RepetitionType.right),
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.md)),

            // Rest Button
            _RepetitionTypeButton(
              title: 'Rest',
              description: 'Rest period',
              icon: Icons.pause_circle_outline,
              onTap: () =>
                  Navigator.of(context).pop(RepetitionType.rest),
            ),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.lg)),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md),
                  ),
                ),
                child: const Text(TrainStrings.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RepetitionTypeButton extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _RepetitionTypeButton({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: AppOpacity.x30),
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.sm)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: AppOpacity.x20),
                      AppColors.accent.withValues(alpha: AppOpacity.x20),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                ),
                child: Icon(
                  icon,
                  color: colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                ),
              ),

              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.xs)),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                          ),
                    ),
                  ],
                ),
              ),

              // Arrow icon
              Icon(
                Icons.arrow_forward_ios,
                color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
