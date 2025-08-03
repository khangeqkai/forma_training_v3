import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/border_radius.dart';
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
    final deviceState = ref.watch(deviceControllerProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Stack(
      children: [
        // Main content
        RefreshIndicator(
          onRefresh: () async {
            await ref
                .read(deviceControllerProvider.notifier)
                .refreshConnectedDevices();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              bottom: 100.0, // Space for the bottom scan button
            ),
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
              ],
            ),
          ),
        ),
        // Bottom scan button positioned like nav bar
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomPadding + AppSpacing.sm,
          child: _buildBottomScanButton(context, isSmallScreen, deviceState),
        ),
      ],
    );
  }

  Widget _buildBottomScanButton(BuildContext context, bool isSmallScreen, deviceState) {
    final containerHeight = isSmallScreen ? 72.0 : 80.0;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final buttonHeight = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: containerHeight,
      margin: EdgeInsets.only(left: sideSpacing, right: sideSpacing),
      child: Center(
        child: Container(
          height: buttonHeight,
          margin: EdgeInsets.symmetric(horizontal: buttonHeight + 16),
          decoration: BoxDecoration(
            color: deviceState.isScanning ? colorScheme.error : colorScheme.surface,
            borderRadius: BorderRadius.circular(AppBorderRadius.button),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppBorderRadius.button),
              onTap: deviceState.isScanning
                  ? () => ref.read(deviceControllerProvider.notifier).stopScan()
                  : () => ref.read(deviceControllerProvider.notifier).startScan(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      deviceState.isScanning ? Icons.stop : Icons.search,
                      color: deviceState.isScanning ? colorScheme.onError : colorScheme.onSurface,
                      size: ResponsiveUtils.responsiveIconSize(context, isSmallScreen ? 20.0 : 24.0),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Text(
                      deviceState.isScanning
                          ? AppStrings.stopScanning
                          : AppStrings.scanForDevicesButton,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * (isSmallScreen ? 14 : 16),
                        color: deviceState.isScanning ? colorScheme.onError : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

}
