import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/widgets/device_settings_widget.dart';
import '../../../device/presentation/widgets/training_test_widget.dart';
import '../../../device/presentation/widgets/calibration_widget.dart';

class DeviceSettingsPage extends ConsumerWidget {
  const DeviceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Remove production tab, only show debug tabs
    const showDebugTabs = kDebugMode;
    const tabCount = showDebugTabs ? 3 : 1;

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context)
                    .colorScheme
                    .primaryContainer, // Auth gradient start
                Theme.of(context).colorScheme.secondary, // Auth gradient end
              ],
            ),
          ),
          child: Stack(
            children: [
            // Main content
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                    
                    // Header section matching home page exactly
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title - give it more space
                        Expanded(
                          child: Text(
                            AppStrings.deviceSettings,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                  ResponsiveUtils.responsiveFontScale(context),
                              height: 1.0,
                            ),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 12)),
                        
                        // Pair Device button - fixed width
                        const PairDeviceButton(),
                      ],
                    ),
                    
                    if (showDebugTabs) ...[
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),
                      const TabBar(
                        tabs: [
                          Tab(
                            icon: Icon(Icons.settings),
                            text: 'Settings',
                          ),
                          Tab(
                            icon: Icon(Icons.fitness_center),
                            text: 'Training Test',
                          ),
                          Tab(
                            icon: Icon(Icons.scale),
                            text: 'Calibration',
                          ),
                        ],
                      ),
                    ],
                    
                    // Tab content
                    Expanded(
                      child: showDebugTabs 
                        ? const TabBarView(
                            children: [
                              DeviceSettingsWidget(),
                              TrainingTestWidget(),
                              CalibrationWidget(),
                            ],
                          )
                        : const Center(
                            child: Text('Device settings only available in debug mode'),
                          ),
                    ),
                  ],
                ),
              ),
            ),
            // Standardized back button
            const StandardizedBackButton(),
            ],
          ),
        ),
      ),
    );
  }
}
