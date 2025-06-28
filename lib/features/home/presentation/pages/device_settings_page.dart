import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
import '../../../device/presentation/widgets/device_connection_widget.dart';
import '../../../device/presentation/widgets/ble_testing_widget.dart';

class DeviceSettingsPage extends ConsumerWidget {
  const DeviceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In production builds, only show production tab
    const showTestingTab = kDebugMode;
    const tabCount = showTestingTab ? 2 : 1;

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
              if (showTestingTab)
                Tab(
                  icon: Icon(Icons.developer_mode),
                  text: 'Testing',
                ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DeviceConnectionWidget(),
            if (showTestingTab) BleTestingWidget(),
          ],
        ),
      ),
    );
  }
}