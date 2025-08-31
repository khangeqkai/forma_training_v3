import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui'; // For ImageFilter
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/gradients.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';

class EnduranceHandIndicatorsWidget extends ConsumerWidget {
  final bool hasReachedThreshold;

  const EnduranceHandIndicatorsWidget({
    super.key,
    required this.hasReachedThreshold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // L-R Containers positioned above KG reading - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            if (!hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm, // Move up by small spacing (8px) for proper gap above polygon
              left: 0,
              right: 0,
              child: const EnduranceHandSelectionWidget(),
            );
          },
        ),
        // Polygon SVG icon positioned under the selected container but above KG container
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final selectedHand = trainingState.selectedHand;
            
            // Only show polygon if threshold reached AND a hand is selected
            if (!hasReachedThreshold || selectedHand == HandSelection.none) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height
                  AppSpacing.md + // Gap between containers
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Position at bottom of L/R container
                  ResponsiveUtils.responsiveIconSize(context, AppIconSizes.polygonIndicator), // Move up by polygon height to align bottom edge
              left: 0,
              right: 0,
              child: Consumer(
                builder: (context, ref, child) {
                  final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
                  final selectedProfile = enduranceProfileState.selectedProfile;
                  
                  // Determine which containers are visible
                  final showLeftContainer = selectedProfile?.targetHands == TargetHands.left || 
                                           selectedProfile?.targetHands == TargetHands.both;
                  final showRightContainer = selectedProfile?.targetHands == TargetHands.right || 
                                            selectedProfile?.targetHands == TargetHands.both;
                  
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final containerCount = (showLeftContainer ? 1 : 0) + (showRightContainer ? 1 : 0);
                      final containerWidth = containerCount > 0 ? constraints.maxWidth / containerCount : 0.0;
                      final iconSize = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.polygonIndicator);
                      
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: Row(
                          children: [
                            // L container area - show SVG only if left is selected AND container is visible
                            if (showLeftContainer)
                              Container(
                                width: containerWidth,
                                alignment: Alignment.center,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (Widget child, Animation<double> animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: selectedHand == HandSelection.left
                                      ? SvgPicture.asset(
                                          'assets/Icons/Polygon_3.svg',
                                          key: const ValueKey('left_polygon'),
                                          width: iconSize,
                                          height: iconSize,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            // R container area - show SVG only if right is selected AND container is visible
                            if (showRightContainer)
                              Container(
                                width: containerWidth,
                                alignment: Alignment.center,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (Widget child, Animation<double> animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: selectedHand == HandSelection.right
                                      ? SvgPicture.asset(
                                          'assets/Icons/Polygon_3.svg',
                                          key: const ValueKey('right_polygon'),
                                          width: iconSize,
                                          height: iconSize,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class EnduranceHandSelectionWidget extends ConsumerWidget {
  const EnduranceHandSelectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final hasData = trainingState.currentSession?.currentValue != null;
    
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      opacity: hasData ? 1.0 : 0.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Determine which containers to show based on profile target hands
          final showLeftContainer = selectedProfile?.targetHands == TargetHands.left || 
                                   selectedProfile?.targetHands == TargetHands.both;
          final showRightContainer = selectedProfile?.targetHands == TargetHands.right || 
                                    selectedProfile?.targetHands == TargetHands.both;
          
          // Calculate container width based on how many containers we're showing
          final containerCount = (showLeftContainer ? 1 : 0) + (showRightContainer ? 1 : 0);
          final containerWidth = containerCount > 0 ? constraints.maxWidth / containerCount : 0.0;
          final containerHeight = ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight);
          
          return Row(
            children: [
              // Left Container (L) with L hand progress - conditional display
              if (showLeftContainer)
                _buildEnduranceHandContainer(
                  context: context,
                  ref: ref,
                  containerWidth: containerWidth,
                  containerHeight: containerHeight,
                  hand: HandSelection.left,
                  label: 'L',
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.only(left: AppSpacing.md, top: AppSpacing.sm),
                ),
              
              // Right Container (R) with R hand progress - conditional display
              if (showRightContainer)
                _buildEnduranceHandContainer(
                  context: context,
                  ref: ref,
                  containerWidth: containerWidth,
                  containerHeight: containerHeight,
                  hand: HandSelection.right,
                  label: 'R',
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(right: AppSpacing.md, top: AppSpacing.sm),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEnduranceHandContainer({
    required BuildContext context,
    required WidgetRef ref,
    required double containerWidth,
    required double containerHeight,
    required HandSelection hand,
    required String label,
    required Alignment alignment,
    required EdgeInsets padding,
  }) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final isSelected = trainingState.selectedHand == hand;
    
    // Get progress data for the specific hand
    String setsProgress;
    String repsProgress;
    
    if (trainingState.currentSession != null && selectedProfile != null) {
      if (hand == HandSelection.left) {
        // Display what user is currently working on (1-based system)
        final currentSet = trainingState.currentSession!.leftCurrentSet;
        final currentRep = trainingState.currentSession!.leftCurrentRep;
        final totalSets = trainingState.currentSession!.leftTotalSets;
        final totalReps = trainingState.currentSession!.leftTotalRepsInCurrentSet;
        
        // Cap displayed values at totals to handle completion state
        final displayCurrentSet = currentSet.clamp(1, totalSets);
        final displayCurrentRep = currentRep.clamp(1, totalReps);
        
        setsProgress = 'sets:$displayCurrentSet/$totalSets';
        repsProgress = 'reps:$displayCurrentRep/$totalReps';
      } else {
        // Display what user is currently working on (1-based system)
        final currentSet = trainingState.currentSession!.rightCurrentSet;
        final currentRep = trainingState.currentSession!.rightCurrentRep;
        final totalSets = trainingState.currentSession!.rightTotalSets;
        final totalReps = trainingState.currentSession!.rightTotalRepsInCurrentSet;
        
        // Cap displayed values at totals to handle completion state
        final displayCurrentSet = currentSet.clamp(1, totalSets);
        final displayCurrentRep = currentRep.clamp(1, totalReps);
        
        setsProgress = 'sets:$displayCurrentSet/$totalSets';
        repsProgress = 'reps:$displayCurrentRep/$totalReps';
      }
    } else {
      // Default values (1-based system)
      setsProgress = 'sets:1/2';
      repsProgress = 'reps:1/12';
    }
    
    return GestureDetector(
      onTap: () {
        // Manual hand switching disabled in endurance training
        // Hand switching is controlled automatically by the training system
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: containerWidth,
        height: containerHeight,
        transform: Matrix4.diagonal3Values(
          isSelected ? 1.0 : 0.98,
          isSelected ? 1.0 : 0.98,
          1.0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorderRadius.card),
          gradient: isSelected ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.maxPullGradient.withValues(alpha: AppOpacity.transparent),
              AppColors.maxPullGradient.withValues(alpha: AppOpacity.light),
              AppColors.maxPullGradient.withValues(alpha: AppOpacity.medium),
            ],
            stops: AppGradients.handSelectionStops,
          ) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppBorderRadius.card),
          child: isSelected ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: AppSpacing.blurRadius, sigmaY: AppSpacing.blurRadius),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppBorderRadius.card),
              ),
              padding: padding,
              alignment: alignment,
              child: Column(
                crossAxisAlignment: alignment == Alignment.topLeft 
                    ? CrossAxisAlignment.start 
                    : CrossAxisAlignment.end,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                      fontSize: AppFontSizes.handSelectionLabel * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w700,
                    ) ?? const TextStyle(),
                    child: Text(label),
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: 0.8),
                      fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w500,
                    ) ?? const TextStyle(),
                    child: Text(setsProgress),
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: 0.8),
                      fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w500,
                    ) ?? const TextStyle(),
                    child: Text(repsProgress),
                  ),
                ],
              ),
            ),
          ) : Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppBorderRadius.card),
            ),
            padding: padding,
            alignment: alignment,
            child: Column(
              crossAxisAlignment: alignment == Alignment.topLeft 
                  ? CrossAxisAlignment.start 
                  : CrossAxisAlignment.end,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isSelected ? 1.0 : AppOpacity.disabled),
                    fontSize: AppFontSizes.handSelectionLabel * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  ) ?? const TextStyle(),
                  child: Text(label),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isSelected ? 0.8 : AppOpacity.disabled),
                    fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w500,
                  ) ?? const TextStyle(),
                  child: Text(setsProgress),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isSelected ? 0.8 : AppOpacity.disabled),
                    fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w500,
                  ) ?? const TextStyle(),
                  child: Text(repsProgress),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}