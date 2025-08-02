import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../device/presentation/widgets/device_connection_widget.dart';
import '../../../device/presentation/widgets/ble_testing_widget.dart';
import '../../../device/presentation/widgets/training_test_widget.dart';
import '../../../device/presentation/widgets/calibration_widget.dart';

class DeviceSettingsPage extends ConsumerWidget {
  const DeviceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In production builds, only show production tab
    const showDebugTabs = kDebugMode;
    const tabCount = showDebugTabs ? 4 : 1;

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
              child: Column(
                children: [
                  // Custom header with tabs
                  Container(
                    padding: EdgeInsets.only(
                      top: ResponsiveUtils.responsiveSpacing(context, 16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          AppStrings.deviceSettings,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.fontSize ??
                                        28) *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                        ),
                        SizedBox(
                            height:
                                ResponsiveUtils.responsiveSpacing(context, 16)),
                        const TabBar(
                          tabs: [
                            Tab(
                              icon: Icon(Icons.settings),
                              text: 'Production',
                            ),
                            if (showDebugTabs)
                              Tab(
                                icon: Icon(Icons.developer_mode),
                                text: 'Testing',
                              ),
                            if (showDebugTabs)
                              Tab(
                                icon: Icon(Icons.fitness_center),
                                text: 'Training Test',
                              ),
                            if (showDebugTabs)
                              Tab(
                                icon: Icon(Icons.scale),
                                text: 'Calibration',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Tab content
                  const Expanded(
                    child: TabBarView(
                      children: [
                        DeviceConnectionWidget(),
                        if (showDebugTabs) BleTestingWidget(),
                        if (showDebugTabs) TrainingTestWidget(),
                        if (showDebugTabs) CalibrationWidget(),
                      ],
                    ),
                  ),
                ],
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
