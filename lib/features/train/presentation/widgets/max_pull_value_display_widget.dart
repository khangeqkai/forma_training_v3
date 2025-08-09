import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

class MaxPullValueDisplayWidget extends ConsumerWidget {
  final bool hasReachedThreshold;

  const MaxPullValueDisplayWidget({
    super.key,
    required this.hasReachedThreshold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    final unitLabel = isMetric ? 'KG' : 'LBS';
    
    return Stack(
      children: [
        // Left max value positioned above L container - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isLeftSelected = trainingState.selectedHand == HandSelection.left;
            
            final leftMaxValue = trainingState.currentSession?.leftMaxValue ?? 0.0;
            final displayValue = isMetric ? leftMaxValue : UnitConversionService.kgToLbs(leftMaxValue);
            
            if (!hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers
                  AppSpacing.xl + // Subtract another 32px to move text up from bottom
                  AppSpacing.sm, // Move down by 8px
              left: AppSpacing.md, // Left padding to match container
              child: Text(
                'max: ${displayValue.toStringAsFixed(1)} $unitLabel',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                  fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          },
        ),
        // Right max value positioned above R container - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isRightSelected = trainingState.selectedHand == HandSelection.right;
            
            final rightMaxValue = trainingState.currentSession?.rightMaxValue ?? 0.0;
            final displayValue = isMetric ? rightMaxValue : UnitConversionService.kgToLbs(rightMaxValue);
            
            if (!hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers
                  AppSpacing.xl + // Subtract another 32px to move text up from bottom
                  AppSpacing.sm, // Move down by 8px
              right: AppSpacing.md, // Right padding to match container
              child: Text(
                'max: ${displayValue.toStringAsFixed(1)} $unitLabel',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                  fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          },
        ),
        // Left effort value positioned below left max value - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isLeftSelected = trainingState.selectedHand == HandSelection.left;
            
            if (!hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers  
                  AppSpacing.xl + // Subtract another 32px (same as max text base position)
                  AppSpacing.lg + // Position 24px below max text
                  AppSpacing.sm, // Move down by 8px
              left: AppSpacing.md, // Left padding to match container
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'effort: ${trainingState.currentSession?.leftEffortTotal.round() ?? 0}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                      fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.local_fire_department,
                    size: 16 * ResponsiveUtils.responsiveFontScale(context),
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                  ),
                ],
              ),
            );
          },
        ),
        // Right effort value positioned below right max value - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isRightSelected = trainingState.selectedHand == HandSelection.right;
            
            if (!hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers  
                  AppSpacing.xl + // Subtract another 32px (same as max text base position)
                  AppSpacing.lg + // Position 24px below max text
                  AppSpacing.sm, // Move down by 8px
              right: AppSpacing.md, // Right padding to match container
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl, // Right-align the row content
                children: [
                  Icon(
                    Icons.local_fire_department,
                    size: 16 * ResponsiveUtils.responsiveFontScale(context),
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'effort: ${trainingState.currentSession?.rightEffortTotal.round() ?? 0}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                      fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}