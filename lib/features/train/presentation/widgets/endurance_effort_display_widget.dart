import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/opacity.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';

/// Widget to display only effort values in endurance mode (no max values)
class EnduranceEffortDisplayWidget extends ConsumerWidget {
  final bool hasReachedThreshold;

  const EnduranceEffortDisplayWidget({
    super.key,
    required this.hasReachedThreshold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!hasReachedThreshold) {
      return const SizedBox.shrink();
    }
    
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    // Determine which effort displays to show based on profile target hands
    final showLeftEffort = selectedProfile?.targetHands == TargetHands.left || 
                          selectedProfile?.targetHands == TargetHands.both;
    final showRightEffort = selectedProfile?.targetHands == TargetHands.right || 
                           selectedProfile?.targetHands == TargetHands.both;
    
    return Stack(
      children: [
        // Left effort value positioned in L container - conditional display
        if (showLeftEffort)
          Consumer(
            builder: (context, ref, child) {
              final trainingState = ref.watch(trainingModeControllerProvider);
              final isLeftSelected = trainingState.selectedHand == HandSelection.left;
              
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
                    AppSpacing.xl - // Position above bottom of container
                    AppSpacing.sm, // Move up slightly for better positioning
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
        // Right effort value positioned in R container - conditional display
        if (showRightEffort)
          Consumer(
            builder: (context, ref, child) {
              final trainingState = ref.watch(trainingModeControllerProvider);
              final isRightSelected = trainingState.selectedHand == HandSelection.right;
              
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
                    AppSpacing.xl - // Position above bottom of container
                    AppSpacing.sm, // Move up slightly for better positioning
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