import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/gradients.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';

/// Hand indicators for structured training showing current hand and progress
class StructuredTrainingHandIndicators extends ConsumerWidget {
  final String profileId;
  final dynamic trainingProfile; // TrainingProfileEntity

  const StructuredTrainingHandIndicators({
    super.key,
    required this.profileId,
    required this.trainingProfile,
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
                  profileId: profileId,
                  trainingProfile: trainingProfile),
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
  final dynamic trainingProfile; // TrainingProfileEntity

  const StructuredTrainingHandSelectionWidget({
    super.key,
    required this.profileId,
    required this.trainingProfile,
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
                sessionState: sessionState,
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
                sessionState: sessionState,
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
    required dynamic sessionState,
    required double containerWidth,
    required double containerHeight,
    required RepetitionType hand,
    required String label,
    required Alignment alignment,
    required EdgeInsets padding,
  }) {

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

    // Calculate enhanced display information for the active hand only
    String? setInfo;
    String? repInfo;
    String? targetInfo;

    if (isSelected && sessionState.currentHandType != RepetitionType.rest) {
      // Calculate set and rep indices
      final int currentRepIndex = sessionState.currentRepIndex;
      int flatIndex = 0;
      int setIndex = 0;
      int repInSetIndex = 0;
      int totalRepsInSet = 0;

      for (var setIdx = 0; setIdx < trainingProfile.sets.length; setIdx++) {
        final set = trainingProfile.sets[setIdx];
        if (flatIndex + set.repetitions.length > currentRepIndex) {
          // Found the set
          setIndex = setIdx;
          repInSetIndex = currentRepIndex - flatIndex;

          // Count work reps of matching hand type in this set
          final workRepsInSet = set.repetitions.where((r) => r.type == hand).toList();
          totalRepsInSet = workRepsInSet.length;

          // Count how many work reps of this hand we've done so far in THIS set
          int completedInSet = 0;
          for (int i = 0; i <= repInSetIndex && i < set.repetitions.length; i++) {
            if (set.repetitions[i].type == hand) {
              completedInSet++;
            }
          }

          setInfo = 'Set ${setIndex + 1}';
          repInfo = 'Rep $completedInSet/$totalRepsInSet';

          // Calculate actual target power in kg using the service
          final currentRep = sessionState.currentRepetition;
          if (currentRep != null && currentRep.targetLoad != null) {
            // Get max pull stats if needed for percentage modes
            MaxPullStatistics? maxPullStats;
            if (trainingProfile.targetPowerMode == TargetPowerMode.percentMaxPull ||
                trainingProfile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
              final maxPullStatsAsync = ref.watch(maxPullStatisticsByDeviceProvider(trainingProfile.deviceId));
              // NO-FALLBACK: never substitute a fabricated default max pull. On
              // a transient fetch error or while loading, leave stats null → no
              // target shown (handled below) instead of a fake 40 kg target.
              maxPullStats = maxPullStatsAsync.when(
                data: (stats) => stats,
                loading: () => null,
                error: (_, __) => null,
              );
            }

            // Calculate actual target in kg
            final targetService = StructuredTrainingTargetService();
            final targetKg = targetService.calculateTargetPower(
              repetition: currentRep,
              targetPowerMode: trainingProfile.targetPowerMode,
              maxPullStats: maxPullStats,
              currentHandType: hand,
            );

            if (targetKg != null) {
              targetInfo = '${targetKg.toStringAsFixed(0)}kg';
            }
          }

          break;
        }
        flatIndex += (set.repetitions.length as int);
      }
    }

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
                        if (setInfo != null) ...[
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
                                          .withValues(alpha: 0.9),
                                      fontSize: GridTypography.size11 *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      height: GridTypography.height11,
                                      fontWeight: FontWeight.w600,
                                    ) ??
                                const TextStyle(),
                            child: Text(setInfo),
                          ),
                        ],
                        if (repInfo != null) ...[
                          SizedBox(
                              height: ResponsiveUtils.responsiveSpacing(
                                  context, 2.0)),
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
                                      fontSize: GridTypography.size10 *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      height: GridTypography.height10,
                                      fontWeight: FontWeight.w500,
                                    ) ??
                                const TextStyle(),
                            child: Text(repInfo),
                          ),
                        ],
                        if (targetInfo != null) ...[
                          SizedBox(
                              height: ResponsiveUtils.responsiveSpacing(
                                  context, 2.0)),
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
                                          .withValues(alpha: 0.7),
                                      fontSize: GridTypography.size10 *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      height: GridTypography.height10,
                                      fontWeight: FontWeight.w400,
                                    ) ??
                                const TextStyle(),
                            child: Text('Target: $targetInfo'),
                          ),
                        ],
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
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
