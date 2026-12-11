import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../training_session_strings.dart';

/// Dims a live training screen while its session starts.
class TrainingStartingOverlay extends StatelessWidget {
  const TrainingStartingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context).colorScheme.scrim.withValues(alpha: AppOpacity.x70),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: onSurface),
            AppSizedBox.heightMd,
            Text(
              TrainingSessionStrings.initializingTraining,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: onSurface,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
