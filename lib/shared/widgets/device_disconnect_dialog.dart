import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/border_radius.dart';
import '../../core/theme/icon_sizes.dart';
import '../../core/theme/responsive_helpers.dart';
import '../../core/constants/app_strings.dart';
import '../../features/device/domain/entities/ble_device_entity.dart';
import '../../features/device/presentation/controllers/device_controller.dart';

class DeviceDisconnectDialog extends ConsumerStatefulWidget {
  final BleDeviceEntity device;

  const DeviceDisconnectDialog({
    super.key,
    required this.device,
  });

  @override
  ConsumerState<DeviceDisconnectDialog> createState() =>
      _DeviceDisconnectDialogState();
}

class _DeviceDisconnectDialogState extends ConsumerState<DeviceDisconnectDialog> {
  bool _isDisconnecting = false;

  Future<void> _disconnectDevice() async {
    setState(() {
      _isDisconnecting = true;
    });

    try {
      await ref
          .read(deviceControllerProvider.notifier)
          .disconnectDevice(widget.device);
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      setState(() {
        _isDisconnecting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.bluetooth_disabled,
            color: Theme.of(context).colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              AppStrings.disconnectDevice,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: AppStrings.areYouSureDisconnect,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
                color: Theme.of(context).colorScheme.onSurface,
              ),
              children: [
                TextSpan(
                  text: ' ${widget.device.name}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const TextSpan(text: '?'),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          
          // Device info container
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
              ),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: Theme.of(context).colorScheme.primary,
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.small),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.device.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                      if (widget.device.hasBatteryLevel) ...[
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                        Row(
                          children: [
                            Icon(
                              Icons.battery_std,
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                              size: ResponsiveUtils.responsiveIconSize(context, 14),
                            ),
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                            Text(
                              widget.device.batteryLevelText,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Connected status indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 14),
                      ),
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                      Text(
                        AppStrings.connected,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isDisconnecting ? null : () => Navigator.of(context).pop(),
          child: Text(
            AppStrings.cancel,
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _isDisconnecting ? null : _disconnectDevice,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
              ),
            ),
          ),
          child: _isDisconnecting
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: ResponsiveUtils.responsiveIconSize(context, 16),
                      height: ResponsiveUtils.responsiveIconSize(context, 16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onError,
                        ),
                      ),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Text(
                      AppStrings.disconnecting,
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                    ),
                  ],
                )
              : Text(
                  AppStrings.disconnect,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                        ResponsiveUtils.responsiveFontScale(context),
                  ),
                ),
        ),
      ],
    );
  }
}