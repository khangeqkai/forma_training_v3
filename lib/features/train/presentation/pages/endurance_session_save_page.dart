import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

class EnduranceSessionSavePage extends ConsumerStatefulWidget {
  const EnduranceSessionSavePage({super.key});

  @override
  ConsumerState<EnduranceSessionSavePage> createState() =>
      _EnduranceSessionSavePageState();
}

class _EnduranceSessionSavePageState extends ConsumerState<EnduranceSessionSavePage> {
  
  Future<void> _handleDiscard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          'Discard Session?',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        content: Text(
          'Are you sure you want to discard this training session? This action cannot be undone.',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Discard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Stop training mode completely
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      
      // Navigate back to endurance profile page
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _handleSave() async {
    // For now, just show a placeholder message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Endurance session saved (placeholder)',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
    
    // Stop training mode completely
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    await trainingController.stopTrainingMode(force: true);
    
    // Navigate back to endurance profile page
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // Return to training session without stopping
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondary,
              ],
            ),
          ),
          child: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                      
                      // Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                            height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: Icon(
                              Icons.timer,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                            ),
                          ),
                          SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Save Endurance Session',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                            ResponsiveUtils.responsiveFontScale(context),
                                        height: 1.0,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                      
                      // Session info placeholder
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.timer,
                                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.massive),
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                              Text(
                                'Endurance Session Complete',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                          ResponsiveUtils.responsiveFontScale(context),
                                    ),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                              if (trainingState.currentSession != null)
                                Text(
                                  'Current Value: ${trainingState.currentSession!.currentValue.toStringAsFixed(1)} kg',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                        fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize! *
                                            ResponsiveUtils.responsiveFontScale(context),
                                      ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _handleDiscard,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.error,
                                minimumSize: Size(
                                  double.infinity,
                                  ResponsiveUtils.responsiveSpacing(context, AppComponentHeights.buttonMedium),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    ResponsiveUtils.responsiveSpacing(context, AppBorderRadius.medium),
                                  ),
                                ),
                              ),
                              child: Text(
                                'Discard',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.onError,
                                      fontWeight: FontWeight.bold,
                                      fontSize: Theme.of(context).textTheme.labelLarge!.fontSize! *
                                          ResponsiveUtils.responsiveFontScale(context),
                                    ),
                              ),
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _handleSave,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.tertiary,
                                minimumSize: Size(
                                  double.infinity,
                                  ResponsiveUtils.responsiveSpacing(context, AppComponentHeights.buttonMedium),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    ResponsiveUtils.responsiveSpacing(context, AppBorderRadius.medium),
                                  ),
                                ),
                              ),
                              child: Text(
                                'Save',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.onTertiary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: Theme.of(context).textTheme.labelLarge!.fontSize! *
                                          ResponsiveUtils.responsiveFontScale(context),
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                    ],
                  ),
                ),
              ),
              StandardizedBackButton(
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}