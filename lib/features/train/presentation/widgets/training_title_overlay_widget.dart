import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/responsive_helpers.dart';

class TrainingTitleOverlayWidget extends StatelessWidget {
  final String title;
  final IconData icon;

  const TrainingTitleOverlayWidget({
    super.key,
    required this.title,
    required this.icon,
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
            Icon(
              icon,
              color: Theme.of(context).colorScheme.onInverseSurface,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.titleOverlay),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface,
                    fontWeight: FontWeight.bold,
                    fontSize:
                        (ResponsiveUtils.isSmallMobile(context) ? AppFontSizes.titleOverlaySmall : AppFontSizes.titleOverlayStandard) *
                            ResponsiveUtils.responsiveFontScale(context),
                    height: AppLineHeights.normal,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}