import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../services/training_animation_service.dart';
import 'centralized_real_time_force_chart.dart';
import 'structured_training_display_widget.dart';
import 'structured_training_hand_indicators.dart';
import 'training_title_overlay_widget.dart';

/// The chart, title, live readout and hand indicators of a structured session.
class StructuredTrainingSessionContent extends StatelessWidget {
  final TrainingProfileEntity profile;
  final bool hasReachedThreshold;

  /// Space under the chart, measured by the page above its safe area.
  final double chartBottomPadding;
  final TrainingAnimationService animationService;

  const StructuredTrainingSessionContent({
    super.key,
    required this.profile,
    required this.hasReachedThreshold,
    required this.chartBottomPadding,
    required this.animationService,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: chartBottomPadding),
          child: CentralizedRealTimeForceChart(
            showTrainingDisplay: false, // Disable chart's PULL display
            structuredTrainingProfileId:
                profile.id, // Pass profile ID for target zones
            structuredTrainingProfile:
                profile, // Pass full profile for targetPowerMode
          ),
        ),
        // Title overlay: the profile name, no icon
        TrainingTitleOverlayWidget(title: profile.name),
        // Custom training display with PULL LH/RH message and kg values
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;

            return StructuredTrainingDisplayWidget(
              profileId: profile.id,
              currentValue: currentValue,
              hasReachedThreshold: hasReachedThreshold,
              animationService: animationService,
            );
          },
        ),
        // Hand indicators always visible
        StructuredTrainingHandIndicators(
          profileId: profile.id,
          trainingProfile: profile,
        ),
      ],
    );
  }
}
