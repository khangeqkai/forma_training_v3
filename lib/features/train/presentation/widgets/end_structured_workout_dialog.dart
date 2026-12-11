import 'package:flutter/material.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../train_strings.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Asks whether to leave a structured workout for the review screen.
///
/// Resolves to true only when the user chooses "End and review". Keep going,
/// tapping outside and the system back gesture all resolve to false, so the
/// session carries on untouched (opening the dialog pauses nothing).
class EndStructuredWorkoutDialog extends StatelessWidget {
  const EndStructuredWorkoutDialog({
    super.key,
    required this.completedReps,
    required this.totalReps,
  });

  final int completedReps;
  final int totalReps;

  static Future<bool> show(
    BuildContext context, {
    required int completedReps,
    required int totalReps,
  }) async {
    final endWorkout = await showGlassDialog<bool>(
      context: context,
      builder: (_) => EndStructuredWorkoutDialog(
        completedReps: completedReps,
        totalReps: totalReps,
      ),
    );
    return endWorkout ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(Icons.flag_outlined),
      title: 'End workout?',
      message: "You've done $completedReps of $totalReps reps. Ending now "
          'opens the review screen, where you can still save them.',
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
            ),
            child: const Text(TrainStrings.keepGoing),
          ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
            ),
            child: const Text(TrainStrings.endAndReview),
          ),
        ),
      ],
    );
  }
}
