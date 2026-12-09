import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Title shown over the chart on every training page.
///
/// [icon] is optional: structured sessions show the profile name alone.
class TrainingTitleOverlayWidget extends StatelessWidget {
  final String title;
  final IconData? icon;

  const TrainingTitleOverlayWidget({
    super.key,
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: Theme.of(context).colorScheme.onSurface,
                size: ResponsiveUtils.responsiveIconSize(
                    context, AppIconSizes.lg),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
            ],
            Flexible(
              child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}