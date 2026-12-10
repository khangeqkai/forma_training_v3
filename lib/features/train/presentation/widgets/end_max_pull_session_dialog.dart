import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../train_strings.dart';

/// Asked when the user leaves a max pull. Keeping going is the safe answer,
/// so it is the filled button; ending opens the save screen (true).
class EndMaxPullSessionDialog extends StatelessWidget {
  const EndMaxPullSessionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(Icons.flag_outlined),
      title: TrainStrings.endMaxPullTitle,
      message: TrainStrings.endMaxPullMessage,
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(TrainStrings.keepGoing),
          ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(TrainStrings.endAndSave),
          ),
        ),
      ],
    );
  }
}
