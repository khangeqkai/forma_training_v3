import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/entities/training_display_config_entity.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../services/training_display_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

class EnduranceTrainingDisplayWidget extends ConsumerWidget {
  final double? currentValue;
  final double? maxValue;
  final int? timeRemaining;
  final bool hasReachedThreshold;

  const EnduranceTrainingDisplayWidget({
    super.key,
    this.currentValue,
    this.maxValue,
    this.timeRemaining,
    this.hasReachedThreshold = false,
  });

  String _getPullMessage(TargetHands targetHands) {
    switch (targetHands) {
      case TargetHands.left:
        return 'PULL LH';
      case TargetHands.right:
        return 'PULL RH';
      case TargetHands.both:
        return 'PULL RH'; // Show RH for both (can be extended later)
    }
  }

  double _getTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }

  dynamic _getBorder(BuildContext context, DisplayStyleEntity style) {
    if (style.borderGradient?.isNotEmpty == true) {
      return GradientBoxBorder(
        gradient: LinearGradient(
          colors: style.borderGradient!,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        width: 2,
      );
    }
    
    // Default gradient border (same as original training display widget)
    return GradientBoxBorder(
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.33),
          Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.33),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: 2,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    
    // Get the training display config for endurance mode
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final currentState = hasReachedThreshold ? TrainingDisplayState.activeReading : TrainingDisplayState.pull;
    final style = config.getStyleForState(currentState);
    
    // Always show either PULL message or current value for endurance
    if (selectedProfile != null) {
      String displayText;
      
      if (!hasReachedThreshold) {
        // Show PULL message before threshold
        displayText = _getPullMessage(selectedProfile.targetHands);
      } else {
        // Show current kg/lbs value after threshold
        final value = currentValue ?? 0.0;
        final displayValue = isMetric ? value : UnitConversionService.kgToLbs(value);
        final unitLabel = isMetric ? 'KG' : 'LBS';
        displayText = '${displayValue.toStringAsFixed(1)} $unitLabel';
      }
      
      return Positioned(
        top: _getTopPosition(context),
        left: 0,
        right: 0,
        child: Transform.translate(
          offset: Offset(0, -35 * ResponsiveUtils.responsiveFontScale(context)),
          child: Material(
            color: Colors.transparent,
            child: AnimatedOpacity(
              duration: style.animationDuration,
              curve: style.animationCurve,
              opacity: 1.0,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
                  vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                ),
                decoration: BoxDecoration(
                  color: Colors.transparent, // Force transparent background
                  borderRadius: AppBorderRadii.card,
                  border: _getBorder(context, style),
                ),
                child: Center(
                  child: Text(
                    displayText,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: style.backgroundColor == null 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 62 * ResponsiveUtils.responsiveFontScale(context), // Reduced by 8 from 70
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    
    // Fallback to empty container if no profile selected
    return const SizedBox.shrink();
  }
}