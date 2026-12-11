import 'package:flutter/material.dart';

import '../../../../core/widgets/unified_bottom_bar.dart';
import '../train_strings.dart';
import '../utils/training_session_utils.dart';

/// Bottom bar of the Playground and max pull screens. Max pull records a
/// result, so it has a Finish pill that opens the save page; Playground
/// records nothing and has Back only.
class TrainingSessionBottomBar extends StatelessWidget {
  const TrainingSessionBottomBar({
    super.key,
    required this.trainingType,
    required this.onBack,
    required this.onFinish,
  });

  final String trainingType;

  /// Null while the user is pulling.
  final VoidCallback? onBack;

  /// Null while pulling or before anything was pulled.
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final backColor =
        TrainingSessionUtils.getBackButtonIconColor(context, trainingType);
    if (trainingType == 'max_pull') {
      return UnifiedBottomBar.backAndAction(
        onBack: onBack,
        backIconColor: backColor,
        icon: Icons.flag_outlined,
        label: TrainStrings.finish,
        onAction: onFinish,
      );
    }
    return UnifiedBottomBar.backOnly(onPressed: onBack, iconColor: backColor);
  }
}
