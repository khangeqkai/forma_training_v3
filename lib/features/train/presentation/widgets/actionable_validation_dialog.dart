import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../pages/training_session_page.dart';

/// Actionable validation dialog for percentage mode failures that can be resolved
class ActionableValidationDialog extends StatelessWidget {
  final String errorMessage;
  final String deviceId;
  final String deviceName;
  final EnduranceProfileEntity profile;
  final Function(EnduranceProfileEntity) onRetryTraining;

  const ActionableValidationDialog({
    super.key,
    required this.errorMessage,
    required this.deviceId,
    required this.deviceName,
    required this.profile,
    required this.onRetryTraining,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 420,
                minHeight: 300,
                maxHeight: MediaQuery.of(context).size.height * 0.8, // 80% of screen height
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Warning Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.2),
                            colorScheme.secondaryContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        color: colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 48),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Max Pull Required',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Error Message
                    Text(
                      errorMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Call to Action
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                        children: [
                          TextSpan(text: _getCallToActionText()),
                          TextSpan(
                            text: deviceName,
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              decorationColor: colorScheme.primary,
                              decorationThickness: 2,
                            ),
                          ),
                          const TextSpan(text: ' now?'),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Action Buttons
                    Row(
                      children: [
                        // No Button - Material 3 Outlined Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('No'),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Yes Button - Material 3 Filled Button
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _startMaxPullFromValidation(context);
                            },
                            child: const Text('Yes'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }

  /// Get appropriate call-to-action text based on the error message
  String _getCallToActionText() {
    final lowerError = errorMessage.toLowerCase();
    
    // Check for specific hand requirements
    if (lowerError.contains('left-hand') || lowerError.contains('left hand')) {
      return 'Would you like to measure your left-hand max with ';
    } else if (lowerError.contains('right-hand') || lowerError.contains('right hand')) {
      return 'Would you like to measure your right-hand max with ';
    } else if (lowerError.contains('both-hands') || lowerError.contains('both hands')) {
      return 'Would you like to measure your both-hands max with ';
    } else if (lowerError.contains('today')) {
      return 'Would you like to measure today\'s max with ';
    }
    
    // Default generic message
    return 'Would you like to measure your max with ';
  }

  /// Determine the specific missing hand from error message
  TargetHands _determineMissingHandFromError(String errorMessage) {
    final lowerError = errorMessage.toLowerCase();
    
    // For "both hands" mode, check what specific hand is missing
    if (lowerError.contains('complete a left-hand max pull session') ||
        lowerError.contains('need left-hand data') ||
        lowerError.contains('only right-hand data')) {
      return TargetHands.left; // Missing left hand data
    } else if (lowerError.contains('complete a right-hand max pull session') ||
               lowerError.contains('need right-hand data') ||
               lowerError.contains('only left-hand data')) {
      return TargetHands.right; // Missing right hand data
    }
    
    // Default to the original profile target if we can't determine specifics
    return profile.targetHands;
  }

  /// Start max pull training from validation failure
  Future<void> _startMaxPullFromValidation(BuildContext context) async {
    // Determine the specific missing hand from the error message
    final missingHand = _determineMissingHandFromError(errorMessage);
    
    // Navigate to max pull with context that we came from endurance validation
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TrainingSessionPage(
          trainingType: 'max_pull',
          returnToTrainings: true, // Flag to indicate return destination
          preferredDeviceId: profile.preferredDeviceId, // Pass device from endurance profile
          targetHands: missingHand, // Pass the specific missing hand instead of profile.targetHands
        ),
      ),
    );
    
    // If user completed max pull (result == true), auto-retry endurance training
    if (result == true && context.mounted) {
      // Small delay to ensure any state updates are processed
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Retry starting endurance training
      onRetryTraining(profile);
    }
  }
}