import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/responsive_helpers.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/border_radius.dart';
import '../../core/constants/app_strings.dart' as constants;
import '../../core/theme/strings.dart' as strings;
import '../../features/device/presentation/controllers/device_controller.dart';
import '../../features/device/domain/entities/ble_device_entity.dart';
import '../../features/home/presentation/widgets/device_pairing_dialog.dart';
import 'device_disconnect_dialog.dart';

class PairDeviceButton extends ConsumerWidget {
  const PairDeviceButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final deviceState = ref.watch(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;
    final isConnecting = deviceState.connectionStep == BleConnectionStep.connecting;
    final connectedDevice =
        isConnected ? deviceState.connectedDevices.first : null;

    return GestureDetector(
      onTap: isConnecting ? null : () {
        if (!isConnected) {
          showDialog(
            context: context,
            builder: (BuildContext context) => const DevicePairingDialog(),
          );
        } else if (connectedDevice != null) {
          showDialog(
            context: context,
            builder: (BuildContext context) => DeviceDisconnectDialog(
              device: connectedDevice,
            ),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
        decoration: BoxDecoration(
          color: isConnecting
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : isConnected
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                  : Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
          ),
          border: Border.all(
            color: isConnecting
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                : isConnected
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isConnecting) ...[
              SizedBox(
                width: ResponsiveUtils.responsiveIconSize(context, 16),
                height: ResponsiveUtils.responsiveIconSize(context, 16),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
            ] else if (!isConnected) ...[
              Icon(
                Icons.bluetooth,
                color:
                    Theme.of(context).colorScheme.secondaryContainer, // Orange
                size: ResponsiveUtils.responsiveIconSize(context, 16),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
            ],
            if (!isSmallScreen || ResponsiveUtils.isTablet(context))
              isConnecting
                  ? Text(
                      'Connecting...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.normal,
                          ),
                    )
                  : isConnected
                      ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(
                                  context, 16),
                            ),
                            SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs)),
                            Text(
                              constants.AppStrings.connected,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        if (connectedDevice?.hasBatteryLevel == true)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.battery_std,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.7),
                                size: ResponsiveUtils.responsiveIconSize(
                                    context, 14),
                              ),
                              SizedBox(
                                  width: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.xs)),
                              Text(
                                connectedDevice!.batteryLevelText,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontSize: Theme.of(context).textTheme.labelSmall!.fontSize! *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      fontWeight: FontWeight.normal,
                                    ),
                              ),
                            ],
                          ),
                      ],
                    )
                  : Text(
                      strings.AppStrings.pairDevice,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer, // Orange
                            fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.normal,
                          ),
                    ),
          ],
        ),
      ),
    );
  }
}