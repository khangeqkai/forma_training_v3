import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';

class TrainingSessionPage extends ConsumerWidget {
  final String trainingType;
  
  const TrainingSessionPage({
    super.key,
    required this.trainingType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'training_session_started',
      feature: 'train',
      context: {
        'training_type': trainingType,
        'page_type': 'training_session',
        'user_intent': 'training_execution',
        'feature_status': 'active',
      },
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, 17.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 17)),
              
              // Header section with back button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () {
                      LoggerService.logUserAction(
                        action: 'training_session_exited',
                        feature: 'train',
                        context: {
                          'training_type': trainingType,
                          'exit_method': 'back_button',
                        },
                      );
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    ),
                  ),
                  
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                  
                  // Training type title
                  Expanded(
                    child: Text(
                      _getTrainingTitle(trainingType),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20 * ResponsiveUtils.responsiveFontScale(context),
                        height: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 40)),
              
              // Main content area
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Training type icon
                      Icon(
                        _getTrainingIcon(trainingType),
                        size: 80,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                      ),
                      AppSizedBox.heightMd,
                      
                      // Training type title
                      Text(
                        _getTrainingTitle(trainingType),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      AppSizedBox.heightSm,
                      
                      // Description
                      Text(
                        _getTrainingDescription(trainingType),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      AppSizedBox.heightLg,
                      
                      // Coming soon message
                      Text(
                        'Training interface coming soon',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTrainingTitle(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return 'Playground';
      case 'max_pull':
        return 'Max pull';
      case 'protocols':
        return 'Protocols';
      default:
        return 'Training';
    }
  }

  String _getTrainingDescription(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return 'Have a muck around.';
      case 'max_pull':
        return 'Test your peak pull force.';
      case 'protocols':
        return '3 ways to improve finger density.';
      default:
        return 'Training session';
    }
  }

  IconData _getTrainingIcon(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return Icons.accessibility_new;
      case 'max_pull':
        return Icons.timeline;
      case 'protocols':
        return Icons.repeat;
      default:
        return Icons.fitness_center;
    }
  }
}