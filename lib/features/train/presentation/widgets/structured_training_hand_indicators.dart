import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/repetition_entity.dart';
import '../controllers/training_session_controller.dart';
import 'structured_training_hand_box.dart';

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
                  35 +
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) -
                  ResponsiveUtils.responsiveSpacing(
                      context, AppComponentSizes.handContainer) -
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
                  35 +
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) -
                  ResponsiveUtils.responsiveSpacing(
                      context, AppComponentSizes.handContainer) -
                  AppSpacing.md +
                  ResponsiveUtils.responsiveSpacing(
                      context, AppComponentSizes.handContainer) -
                  ResponsiveUtils.responsiveIconSize(
                      context, AppIconSizes.sm),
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
                                    context, AppIconSizes.sm),
                                height: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.sm),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  AppSizedBox.widthSm,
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
                                    context, AppIconSizes.sm),
                                height: ResponsiveUtils.responsiveIconSize(
                                    context, AppIconSizes.sm),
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

    // During rest the box that goes next is the active one (look ahead).
    final int anchorIndex = sessionState.currentHandType == RepetitionType.rest
        ? sessionState.currentRepIndex + 1
        : sessionState.currentRepIndex;
    final List reps = sessionState.repetitions;
    final RepetitionType? activeHand =
        anchorIndex >= 0 && anchorIndex < reps.length
            ? reps[anchorIndex].type
            : null;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      opacity: hasData ? 1.0 : 0.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Two boxes side by side with a gap between them
          final containerWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
          final containerHeight = ResponsiveUtils.responsiveSpacing(
              context, AppComponentSizes.handContainer);

          Widget box(RepetitionType hand, String name) {
            return StructuredTrainingHandBox(
              handName: name,
              isActive: activeHand == hand,
              progress: _progressFor(hand, anchorIndex, activeHand == hand, reps),
              width: containerWidth,
              height: containerHeight,
            );
          }

          return Row(
            children: [
              box(RepetitionType.left, 'Left hand'),
              AppSizedBox.widthSm,
              box(RepetitionType.right, 'Right hand'),
            ],
          );
        },
      ),
    );
  }

  /// The rep a hand's box shows: the anchor rep for the active hand, else the
  /// hand's next rep after the anchor (or its last rep if none are left).
  HandBoxProgress? _progressFor(
      RepetitionType hand, int anchorIndex, bool isActive, List reps) {
    int? target;
    if (isActive) {
      target = anchorIndex;
    } else {
      for (var i = anchorIndex + 1; i < reps.length; i++) {
        if (reps[i].type == hand) {
          target = i;
          break;
        }
      }
      if (target == null) {
        for (var i = (anchorIndex < reps.length ? anchorIndex : reps.length - 1);
            i >= 0;
            i--) {
          if (reps[i].type == hand) {
            target = i;
            break;
          }
        }
      }
    }
    if (target == null) return null;

    final sets = trainingProfile.sets;
    int flatIndex = 0;
    for (var setIdx = 0; setIdx < sets.length; setIdx++) {
      final set = sets[setIdx];
      final int length = set.repetitions.length;
      if (flatIndex + length > target) {
        final int inSet = target - flatIndex;
        int total = 0;
        int done = 0;
        for (var i = 0; i < length; i++) {
          if (set.repetitions[i].type == hand) {
            total++;
            if (i <= inSet) done++;
          }
        }
        if (total == 0) return null;
        return HandBoxProgress(
          rep: done,
          totalReps: total,
          set: setIdx + 1,
          totalSets: sets.length as int,
        );
      }
      flatIndex += length;
    }
    return null;
  }
}
