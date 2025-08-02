import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../widgets/hand_selection_widget.dart';

class MaxPullHandIndicatorsWidget extends ConsumerWidget {
  final bool hasReachedThreshold;

  const MaxPullHandIndicatorsWidget({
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
              child: const HandSelectionWidget(),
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final containerWidth = constraints.maxWidth / 2; // Same calculation as L container
                  final iconSize = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.polygonIndicator);
                  
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Row(
                      children: [
                        // L container area - show SVG only if left is selected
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
                        // R container area - show SVG only if right is selected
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
              ),
            );
          },
        ),
      ],
    );
  }
}