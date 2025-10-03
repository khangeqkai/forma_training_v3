import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/gradients.dart';
import '../../domain/entities/repetition_entity.dart';
import '../controllers/training_session_controller.dart';

/// Hand indicators for structured training showing current hand and progress
class StructuredTrainingHandIndicators extends ConsumerWidget {
  final String profileId;

  const StructuredTrainingHandIndicators({
    super.key,
    required this.profileId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox.expand(
      child: Stack(
        children: [
        // L-R Containers positioned above KG reading - always visible
        Consumer(
          builder: (context, ref, child) {
            return Positioned(
              top: (MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom) /
                  3 -
                  35 * ResponsiveUtils.responsiveFontScale(context) +
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) -
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.containerHeight) -
                  AppSpacing.md -
                  AppSpacing.sm,
              left: 0,
              right: 0,
              child: StructuredTrainingHandSelectionWidget(
                  profileId: profileId),
            );
          },
        ),
        // Polygon SVG icon positioned under the selected container
        Consumer(
          builder: (context, ref, child) {
            final sessionState =
                ref.watch(trainingSessionControllerProvider(profileId));
            final currentHandType = sessionState.currentHandType;

            // Only show polygon if a hand is selected
            if (currentHandType == null ||
                currentHandType == RepetitionType.rest) {
              return const SizedBox.shrink();
            }

            return Positioned(
              top: (MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom) /
                  3 -
                  35 * ResponsiveUtils.responsiveFontScale(context) +
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) -
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.containerHeight) -
                  AppSpacing.md +
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.containerHeight) -
                  ResponsiveUtils.responsiveIconSize(
                      context, AppIconSizes.polygonIndicator),
              left: 0,
              right: 0,
              child: Row(
                children: [
                  // Left side polygon
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: currentHandType == RepetitionType.left
                            ? SvgPicture.asset(
                                'assets/Icons/Polygon_3.svg',
                                key: const ValueKey('left_polygon'),
                                width: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.polygonIndicator),
                                height: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.polygonIndicator),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  // Right side polygon
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: currentHandType == RepetitionType.right
                            ? SvgPicture.asset(
                                'assets/Icons/Polygon_3.svg',
                                key: const ValueKey('right_polygon'),
                                width: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.polygonIndicator),
                                height: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.polygonIndicator),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        ],
      ),
    );
  }
}

class StructuredTrainingHandSelectionWidget extends ConsumerWidget {
  final String profileId;

  const StructuredTrainingHandSelectionWidget({
    super.key,
    required this.profileId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(trainingSessionControllerProvider(profileId));
    final hasData = sessionState.isActive;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      opacity: hasData ? 1.0 : 0.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final containerWidth = constraints.maxWidth / 2;
          final containerHeight =
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight);

          return Row(
            children: [
              _buildHandContainer(
                context: context,
                ref: ref,
                containerWidth: containerWidth,
                containerHeight: containerHeight,
                hand: RepetitionType.left,
                label: 'L',
                alignment: Alignment.topLeft,
                padding: const EdgeInsets.only(left: AppSpacing.md, top: AppSpacing.sm),
              ),
              _buildHandContainer(
                context: context,
                ref: ref,
                containerWidth: containerWidth,
                containerHeight: containerHeight,
                hand: RepetitionType.right,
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

  Widget _buildHandContainer({
    required BuildContext context,
    required WidgetRef ref,
    required double containerWidth,
    required double containerHeight,
    required RepetitionType hand,
    required String label,
    required Alignment alignment,
    required EdgeInsets padding,
  }) {
    final sessionState = ref.watch(trainingSessionControllerProvider(profileId));

    // During rest, highlight the NEXT hand (look ahead to next rep)
    bool isSelected;
    if (sessionState.currentHandType == RepetitionType.rest) {
      // Look ahead to next rep
      final nextRepIndex = sessionState.currentRepIndex + 1;
      if (nextRepIndex < sessionState.repetitions.length) {
        final nextRep = sessionState.repetitions[nextRepIndex];
        isSelected = nextRep.type == hand;
      } else {
        isSelected = false; // No next rep
      }
    } else {
      isSelected = sessionState.currentHandType == hand;
    }

    // Get hand-specific progress text
    final progressText = hand == RepetitionType.left
        ? sessionState.leftHandProgressText
        : sessionState.rightHandProgressText;

    return GestureDetector(
      onTap: () {
        // Manual hand switching disabled - controlled by repetition matrix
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
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.maxPullGradient.withValues(alpha: AppOpacity.transparent),
                    AppColors.maxPullGradient.withValues(alpha: AppOpacity.light),
                    AppColors.maxPullGradient.withValues(alpha: AppOpacity.medium),
                  ],
                  stops: AppGradients.handSelectionStops,
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppBorderRadius.card),
          child: isSelected
              ? BackdropFilter(
                  filter: ImageFilter.blur(
                      sigmaX: AppSpacing.blurRadius,
                      sigmaY: AppSpacing.blurRadius),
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
                          style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onInverseSurface,
                                    fontSize: AppFontSizes.handSelectionLabel *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    fontWeight: FontWeight.w700,
                                  ) ??
                              const TextStyle(),
                          child: Text(label),
                        ),
                        SizedBox(
                            height: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.xs)),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onInverseSurface
                                        .withValues(alpha: 0.8),
                                    fontSize: 12 *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    fontWeight: FontWeight.w500,
                                  ) ??
                              const TextStyle(),
                          child: Text(progressText),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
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
                        style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onInverseSurface
                                      .withValues(alpha: AppOpacity.disabled),
                                  fontSize: AppFontSizes.handSelectionLabel *
                                      ResponsiveUtils.responsiveFontScale(context),
                                  fontWeight: FontWeight.w400,
                                ) ??
                            const TextStyle(),
                        child: Text(label),
                      ),
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.xs)),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onInverseSurface
                                      .withValues(alpha: AppOpacity.disabled),
                                  fontSize: 12 *
                                      ResponsiveUtils.responsiveFontScale(context),
                                  fontWeight: FontWeight.w500,
                                ) ??
                            const TextStyle(),
                        child: Text(progressText),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
