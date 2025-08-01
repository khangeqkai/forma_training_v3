import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../controllers/device_controller.dart';
import 'device_scanning_widget.dart';
import 'connection_status_widget.dart';

class DeviceConnectionWidget extends ConsumerStatefulWidget {
  const DeviceConnectionWidget({super.key});

  @override
  ConsumerState<DeviceConnectionWidget> createState() =>
      _DeviceConnectionWidgetState();
}

class _DeviceConnectionWidgetState extends ConsumerState<DeviceConnectionWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Refresh connected devices on widget initialization with timeout handling
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(deviceControllerProvider.notifier)
          .refreshConnectedDevicesWithTimeout();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(deviceControllerProvider.notifier)
            .refreshConnectedDevices();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header
            Text(
              AppStrings.formaDevice,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
            ),

            AppSizedBox.heightSm,

            Text(
              AppStrings.deviceConnectionDescription,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),

            AppSizedBox.heightLg,

            // Connection status section
            const ConnectionStatusWidget(),

            AppSizedBox.heightMd,

            // Device scanning section (now includes found devices and connection)
            const DeviceScanningWidget(),

            // Add some bottom padding for better scrolling experience
            AppSizedBox.heightXl,
          ],
        ),
      ),
    );
  }

}
