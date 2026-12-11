import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/repetition_entity.dart';
import '../controllers/training_session_controller.dart';
import '../utils/training_screen_layout.dart';
import 'hand_box.dart';
import 'structured_training_hand_box.dart';

/// The hand boxes of a structured session and the arrow under the active
/// one, placed by [TrainingScreenLayout] so they stay under the title.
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
    final layout = TrainingScreenLayout.of(context);
    final hand = ref.watch(trainingSessionControllerProvider(profileId)
        .select((s) => s.currentHandType));

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
            top: layout.handBoxTop,
            left: 0,
            right: 0,
            child: StructuredTrainingHandSelectionWidget(
              profileId: profileId,
              trainingProfile: trainingProfile,
              height: layout.handBoxHeight,
            ),
          ),
          Positioned(
            top: layout.arrowTop,
            left: 0,
            right: 0,
            child: HandArrowRow(
              left: hand == RepetitionType.left,
              right: hand == RepetitionType.right,
              size: layout.arrowSize,
            ),
          ),
        ],
      ),
    );
  }
}

class StructuredTrainingHandSelectionWidget extends ConsumerWidget {
  final String profileId;
  final dynamic trainingProfile; // TrainingProfileEntity

  /// Box height from [TrainingScreenLayout].
  final double height;

  const StructuredTrainingHandSelectionWidget({
    super.key,
    required this.profileId,
    required this.trainingProfile,
    required this.height,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState =
        ref.watch(trainingSessionControllerProvider(profileId));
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
      duration: AppDurations.slow,
      curve: Curves.easeInOut,
      opacity: hasData ? 1.0 : 0.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Two boxes side by side with a gap between them
          final containerWidth = (constraints.maxWidth - AppSpacing.sm) / 2;

          Widget box(RepetitionType hand, String name) {
            return StructuredTrainingHandBox(
              handName: name,
              isActive: activeHand == hand,
              progress:
                  _progressFor(hand, anchorIndex, activeHand == hand, reps),
              width: containerWidth,
              height: height,
            );
          }

          return Row(
            children: [
              box(RepetitionType.left, 'Left hand'),
              const SizedBox(width: AppSpacing.sm),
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
        for (var i =
                (anchorIndex < reps.length ? anchorIndex : reps.length - 1);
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
