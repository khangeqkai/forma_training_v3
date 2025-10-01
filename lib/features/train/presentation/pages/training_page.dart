import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import 'training_configuration_page.dart';

class TrainingPage extends StatelessWidget {
  const TrainingPage({super.key});

  void _handleAddTrainingProgram(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TrainingConfigurationPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer, // Auth gradient start
              Theme.of(context).colorScheme.secondary, // Auth gradient end
            ],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.pageContent)),

                    // Header with title and pair device button
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Expanded(
                          child: Text(
                            'Training',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .fontSize! *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.smMd)),

                        // Pair Device button
                        const PairDeviceButton(),
                      ],
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Empty state content
                    Expanded(
                      child: Center(
                        child: Text(
                          'No training programs yet',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.6),
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom navigation bar with back and add buttons
            UnifiedBottomBar.backAndAdd(
              onBack: () => Navigator.of(context).pop(),
              onAdd: () => _handleAddTrainingProgram(context),
            ),
          ],
        ),
      ),
    );
  }
}