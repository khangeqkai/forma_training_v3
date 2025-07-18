import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/entities/device_connection_state.dart';
import '../controllers/device_controller.dart';

class ConnectionStatusWidget extends ConsumerWidget {
  const ConnectionStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceState = ref.watch(deviceControllerProvider);
    
    // Debug logging
    LoggerService.debug('ConnectionStatusWidget: Rebuilding with ${deviceState.connectedDevices.length} connected devices');
    LoggerService.debug('ConnectionStatusWidget: Connection step: ${deviceState.connectionStep}');
    
    // Validate device data before rendering
    for (final device in deviceState.connectedDevices) {
      if (device.name.isEmpty || device.id.isEmpty) {
        LoggerService.error('ConnectionStatusWidget: Found device with empty data - name: ${device.name}, id: ${device.id}');
      }
    }
    
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppBorderRadii.large,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.connectionStatus,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildConnectionIndicator(context, deviceState),
            ],
          ),
          
          AppSizedBox.heightMd,
          
          if (deviceState.connectedDevices.isEmpty) ...[
            _buildNoConnectionState(context),
          ] else ...[
            ...deviceState.connectedDevices.map((device) => 
              _buildConnectedDeviceItem(context, ref, device)
            ),
          ],
          
          // Connection progress
          if (deviceState.connectionStep == BleConnectionStep.connecting) ...[
            AppSizedBox.heightMd,
            _buildConnectionProgress(context, deviceState),
          ],
          
          // Last connection attempt info
          if (deviceState.lastConnectionTime != null) ...[
            AppSizedBox.heightSm,
            _buildLastConnectionInfo(context, deviceState),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectionIndicator(BuildContext context, DeviceConnectionState deviceState) {
    Color indicatorColor;
    IconData indicatorIcon;
    String tooltip;

    switch (deviceState.connectionStep) {
      case BleConnectionStep.connected:
        // Use tertiary color for success state - works well in both light and dark modes
        indicatorColor = Theme.of(context).colorScheme.tertiary;
        indicatorIcon = Icons.bluetooth_connected;
        tooltip = 'Connected';
        break;
      case BleConnectionStep.connecting:
        indicatorColor = Theme.of(context).colorScheme.primary;
        indicatorIcon = Icons.bluetooth_searching;
        tooltip = 'Connecting';
        break;
      case BleConnectionStep.disconnecting:
        // Use a warning color that adapts to theme
        indicatorColor = Theme.of(context).colorScheme.secondary;
        indicatorIcon = Icons.bluetooth_disabled;
        tooltip = 'Disconnecting';
        break;
      case BleConnectionStep.error:
        indicatorColor = Theme.of(context).colorScheme.error;
        indicatorIcon = Icons.error_outline;
        tooltip = 'Connection Error';
        break;
      case BleConnectionStep.disconnected:
      default:
        indicatorColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);
        indicatorIcon = Icons.bluetooth_disabled;
        tooltip = 'Disconnected';
        break;
    }

    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: indicatorColor.withValues(alpha: 0.1),
          borderRadius: AppBorderRadii.small,
        ),
        child: Icon(
          indicatorIcon,
          color: indicatorColor,
          size: AppIconSizes.small,
        ),
      ),
    );
  }

  Widget _buildNoConnectionState(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.bluetooth_disabled,
          size: AppIconSizes.extraLarge,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        AppSizedBox.heightSm,
        Text(
          AppStrings.noDevicesConnected,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        AppSizedBox.heightXs,
        Text(
          AppStrings.scanForDevices,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedDeviceItem(BuildContext context, WidgetRef ref, BleDeviceEntity device) {
    return Container(
      padding: AppEdgeInsets.sm,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.medium,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: AppBorderRadii.small,
            ),
            child: Icon(
              Icons.fitness_center,
              color: Theme.of(context).colorScheme.onPrimary,
              size: AppIconSizes.small,
            ),
          ),
          
          AppSizedBox.widthSm,
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name.isNotEmpty ? device.name : 'Unknown Device',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Connected • ${device.id.isNotEmpty ? device.id.substring(0, 8) : 'Unknown ID'}...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          
          IconButton(
            onPressed: () => _showDisconnectDialog(context, ref, device),
            icon: Icon(
              Icons.close,
              color: Theme.of(context).colorScheme.error,
              size: AppIconSizes.small,
            ),
            tooltip: 'Disconnect',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionProgress(BuildContext context, DeviceConnectionState deviceState) {
    final connectingDevice = deviceState.connectingDevice;
    if (connectingDevice == null) return const SizedBox.shrink();

    return Container(
      padding: AppEdgeInsets.sm,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.medium,
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppIconSizes.small,
            height: AppIconSizes.small,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          
          AppSizedBox.widthSm,
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connecting to ${connectingDevice.name}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (deviceState.connectionAttempts > 1)
                  Text(
                    '${AppStrings.attempt} ${deviceState.connectionAttempts}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastConnectionInfo(BuildContext context, DeviceConnectionState deviceState) {
    final lastConnection = deviceState.lastConnectionTime;
    if (lastConnection == null) return const SizedBox.shrink();

    final timeDifference = DateTime.now().difference(lastConnection);
    final timeAgo = timeDifference.inMinutes < 1 
        ? AppStrings.justNow
        : timeDifference.inHours < 1
            ? '${timeDifference.inMinutes}m ago'
            : '${timeDifference.inHours}h ago';

    return Text(
      '${AppStrings.lastConnectionAttempt}: $timeAgo',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
      ),
    );
  }

  void _showDisconnectDialog(BuildContext context, WidgetRef ref, BleDeviceEntity device) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.bluetooth_disabled,
              color: Theme.of(context).colorScheme.error,
            ),
            AppSizedBox.widthSm,
            const Text(AppStrings.disconnectDevice),
          ],
        ),
        content: Text(
          '${AppStrings.areYouSureDisconnect} "${device.name}"?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              LoggerService.info('ConnectionStatusWidget: Disconnect button pressed for device: ${device.name}');
              Navigator.of(context).pop();
              ref.read(deviceControllerProvider.notifier).disconnectDevice(device);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text(AppStrings.disconnect),
          ),
        ],
      ),
    );
  }
}