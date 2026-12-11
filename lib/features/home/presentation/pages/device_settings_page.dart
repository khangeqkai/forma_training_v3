import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/widgets/device_settings_widget.dart';
import '../../../../core/theme/app_theme.dart';
// Hidden tabs - code preserved for future use
// import '../../../device/presentation/widgets/training_test_widget.dart';
// import '../../../device/presentation/widgets/calibration_widget.dart';

class DeviceSettingsPage extends ConsumerWidget {
  const DeviceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.backgroundTop, // Auth gradient start
                AppColors.backgroundBottom, // Auth gradient end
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
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        
                        // Pair Device button - fixed width
                        const PairDeviceButton(),
                      ],
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),
                    
                    // Direct settings content with bottom padding for back button
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: BottomBarGeometry.of(context).contentClearance, // Space for back button
                        ),
                        child: const DeviceSettingsWidget(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Unified back button with proper callback
            UnifiedBottomBar.backOnly(
              onPressed: () => Navigator.of(context).pop(),
            ),
            ],
          ),
        ));
  }
}
