import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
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
        appBar: AppBar(
          title: const Text(AppStrings.deviceSettings),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          bottom: const TabBar(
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
        ),
        body: const TabBarView(
          children: [
            DeviceConnectionWidget(),
            if (showDebugTabs) BleTestingWidget(),
            if (showDebugTabs) TrainingTestWidget(),
            if (showDebugTabs) CalibrationWidget(),
          ],
        ),
      ),
    );
  }
}