import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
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
                'Connection Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildConnectionIndicator(context, deviceState),
            ],
          ),
          
          const SizedBox(height: 16),
          
          if (deviceState.connectedDevices.isEmpty) ...[
            _buildNoConnectionState(context),
          ] else ...[
            ...deviceState.connectedDevices.map((device) => 
              _buildConnectedDeviceItem(context, ref, device)
            ),
          ],
          
          // Connection progress
          if (deviceState.connectionStep == BleConnectionStep.connecting) ...[
            const SizedBox(height: 16),
            _buildConnectionProgress(context, deviceState),
          ],
          
          // Last connection attempt info
          if (deviceState.lastConnectionTime != null) ...[
            const SizedBox(height: 8),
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
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: indicatorColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          indicatorIcon,
          color: indicatorColor,
          size: 16,
        ),
      ),
    );
  }

  Widget _buildNoConnectionState(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.bluetooth_disabled,
          size: 32,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        const SizedBox(height: 8),
        Text(
          'No devices connected',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Scan for devices to connect to your Forma device',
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
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.fitness_center,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 16,
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Connected • ${device.id.substring(0, 8)}...',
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
              size: 18,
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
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
                    'Attempt ${deviceState.connectionAttempts}',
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
        ? 'Just now'
        : timeDifference.inHours < 1
            ? '${timeDifference.inMinutes}m ago'
            : '${timeDifference.inHours}h ago';

    return Text(
      'Last connection attempt: $timeAgo',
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
            const SizedBox(width: 8),
            const Text('Disconnect Device'),
          ],
        ),
        content: Text(
          'Are you sure you want to disconnect from "${device.name}"?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(deviceControllerProvider.notifier).disconnectDevice(device);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }
}