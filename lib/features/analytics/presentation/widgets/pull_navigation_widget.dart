import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/component_heights.dart';
import '../controllers/pull_navigation_controller.dart';
import '../../../../core/theme/typography.dart';

/// Widget for navigating between individual pulls with left/right buttons
class PullNavigationWidget extends ConsumerWidget {
  final int totalPulls;
  final int currentPullIndex;

  const PullNavigationWidget({
    super.key,
    required this.totalPulls,
    required this.currentPullIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (totalPulls == 0) {
      return const SizedBox.shrink();
    }

    final currentNumber = currentPullIndex + 1;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button
          _NavigationButton(
            icon: Icons.chevron_left,
            onPressed: () {
              ref.read(pullNavigationControllerProvider.notifier).previousPull(totalPulls);
            },
            enabled: totalPulls > 1,
          ),

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Pull counter
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              '$currentNumber / $totalPulls',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height16,
                  ),
            ),
          ),

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Next button
          _NavigationButton(
            icon: Icons.chevron_right,
            onPressed: () {
              ref.read(pullNavigationControllerProvider.notifier).nextPull(totalPulls);
            },
            enabled: totalPulls > 1,
          ),
        ],
      ),
    );
  }
}

/// Navigation button component
class _NavigationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool enabled;

  const _NavigationButton({
    required this.icon,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: ResponsiveUtils.responsiveSpacing(context, AppComponentHeights.buttonMedium),
          height: ResponsiveUtils.responsiveSpacing(context, AppComponentHeights.buttonMedium),
          decoration: BoxDecoration(
            color: enabled
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : Theme.of(context).colorScheme.surface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: enabled
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: enabled
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
            size: ResponsiveUtils.responsiveIconSize(context, 24),
          ),
        ),
      ),
    );
  }
}
