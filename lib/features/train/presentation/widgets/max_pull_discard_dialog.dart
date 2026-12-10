import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../analytics/presentation/widgets/insight_force_format.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../train_strings.dart';
import 'discard_confirmation_dialog.dart';

/// Asks before a finished max pull test is thrown away, naming the peaks
/// that would be lost. Resolves to true only on Discard.
class MaxPullDiscardDialog extends ConsumerWidget {
  const MaxPullDiscardDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final session =
        trainingState.unsavedSession ?? trainingState.currentSession;
    final format = InsightForceFormat.watch(ref);
    final left = session != null && session.leftMaxValue > 0
        ? TrainStrings.handPeak(
            TrainStrings.leftHand, format.withUnit(session.leftMaxValue))
        : null;
    final right = session != null && session.rightMaxValue > 0
        ? TrainStrings.handPeak(
            left == null ? TrainStrings.rightHand : TrainStrings.rightHandLower,
            format.withUnit(session.rightMaxValue))
        : null;
    final peaks = left != null && right != null
        ? TrainStrings.bothPeaks(left, right)
        : left ?? right;

    return DiscardConfirmationDialog(
      title: TrainStrings.discardMaxPullTitle,
      message: peaks == null
          ? TrainStrings.discardMaxPullNothing
          : TrainStrings.discardMaxPullPeaks(peaks),
    );
  }
}
