import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/session_filter_controller.dart';
import 'session_filter_dialog.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

class FilterButtonWidget extends ConsumerWidget {
  const FilterButtonWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(sessionFilterControllerProvider);
    final hasActiveFilters = filter.hasActiveFilters;
    final activeFilterCount = filter.activeFilterCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: hasActiveFilters 
                ? Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
            ),
            border: Border.all(
              color: hasActiveFilters 
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30)
                  : Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showFilterDialog(context),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
              ),
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                child: Icon(
                  Icons.filter_list,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                  color: hasActiveFilters 
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                ),
              ),
            ),
          ),
        ),
        
        // Active filter count badge
        if (hasActiveFilters && activeFilterCount > 0)
          Positioned(
            right: -AppSpacing.xs,
            top: -AppSpacing.xs,
            child: Container(
              width: _badgeSize,
              height: _badgeSize,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  activeFilterCount.toString(),
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The count badge: big enough for a 12px digit inside its 2px ring.
  static const double _badgeSize = AppSpacing.lg;

  void _showFilterDialog(BuildContext context) {
    showGlassDialog(
      context: context,
      builder: (context) => const SessionFilterDialog(),
    );
  }
}