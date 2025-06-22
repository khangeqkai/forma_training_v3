import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/entities/device_connection_state.dart';
import '../controllers/device_controller.dart';
import '../../core/ble_constants.dart';

class DeviceScanningWidget extends ConsumerWidget {
  const DeviceScanningWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceState = ref.watch(deviceControllerProvider);
    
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
                'Forma Device Scanner',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (deviceState.isScanning)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Status indicator
          _buildStatusIndicator(context, deviceState),
          
          const SizedBox(height: 16),
          
          // Scan button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: deviceState.isScanning 
                  ? () => ref.read(deviceControllerProvider.notifier).stopScan()
                  : () => ref.read(deviceControllerProvider.notifier).startScan(),
              icon: Icon(
                deviceState.isScanning ? Icons.stop : Icons.search,
                size: 20,
              ),
              label: Text(deviceState.isScanning ? 'Stop Scanning' : 'Scan for Devices'),
              style: ElevatedButton.styleFrom(
                backgroundColor: deviceState.isScanning 
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                foregroundColor: deviceState.isScanning 
                    ? Theme.of(context).colorScheme.onError
                    : Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          
          // Error message
          if (deviceState.error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      deviceState.error!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref.read(deviceControllerProvider.notifier).clearError(),
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      size: 16,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                  ),
                ],
              ),
            ),
          ],
          
          // Found devices section
          if (deviceState.discoveredDevices.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildFoundDevicesSection(context, ref, deviceState),
          ],
          
          // Permission status
          if (!deviceState.isBluetoothEnabled || 
              !deviceState.hasLocationPermission || 
              !deviceState.hasBluetoothPermission) ...[
            const SizedBox(height: 12),
            _buildPermissionStatus(context, deviceState),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context, DeviceConnectionState deviceState) {
    String statusText;
    Color statusColor;
    IconData statusIcon;

    switch (deviceState.scanState) {
      case BleScanState.idle:
        statusText = 'Ready to scan';
        statusColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
        statusIcon = Icons.bluetooth_searching;
        break;
      case BleScanState.scanning:
        statusText = 'Scanning for Forma devices...';
        statusColor = Theme.of(context).colorScheme.primary;
        statusIcon = Icons.bluetooth_searching;
        break;
      case BleScanState.found:
        statusText = '${deviceState.discoveredDevices.length} Forma device${deviceState.discoveredDevices.length == 1 ? '' : 's'} found';
        statusColor = Theme.of(context).colorScheme.primary;
        statusIcon = Icons.bluetooth_connected;
        break;
      case BleScanState.error:
        statusText = 'Scan failed';
        statusColor = Theme.of(context).colorScheme.error;
        statusIcon = Icons.bluetooth_disabled;
        break;
    }

    return Row(
      children: [
        Icon(
          statusIcon,
          color: statusColor,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          statusText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionStatus(BuildContext context, DeviceConnectionState deviceState) {
    final List<String> missingPermissions = [];
    
    if (!deviceState.isBluetoothEnabled) {
      missingPermissions.add('Bluetooth must be enabled');
    }
    if (!deviceState.hasBluetoothPermission) {
      missingPermissions.add('Bluetooth permission required');
    }
    if (!deviceState.hasLocationPermission) {
      missingPermissions.add('Location permission required');
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Setup Required',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...missingPermissions.map((permission) => Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 4),
            child: Text(
              '• $permission',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildFoundDevicesSection(BuildContext context, WidgetRef ref, DeviceConnectionState deviceState) {
    // Get the best device (strongest signal) 
    // TEMPORARY: Show all devices for debugging (normally filter for Forma devices)
    final devices = deviceState.discoveredDevices
        // .where((device) => device.name.startsWith(BleConstants.formaDevicePrefix))
        .toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
    
    if (devices.isEmpty) return const SizedBox.shrink();
    
    final bestDevice = devices.first;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Forma Device Found!',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.bluetooth,
                    color: Theme.of(context).colorScheme.primary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bestDevice.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Signal: ${_getSignalStrengthText(bestDevice.rssi)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildConnectButton(context, ref, bestDevice, deviceState),
              ],
            ),
          ),
          
          if (devices.length > 1) ...[
            const SizedBox(height: 8),
            Text(
              '${devices.length - 1} other device${devices.length > 2 ? 's' : ''} found nearby',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context, WidgetRef ref, BleDeviceEntity device, DeviceConnectionState deviceState) {
    final isConnecting = deviceState.connectingDevice?.id == device.id;
    final isConnected = device.isConnected;
    
    if (isConnected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              'Connected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
    
    return ElevatedButton.icon(
      onPressed: isConnecting ? null : () => _handleConnect(context, ref, device),
      icon: isConnecting 
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          : const Icon(Icons.link, size: 16),
      label: Text(isConnecting ? 'Connecting...' : 'Connect'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        minimumSize: Size.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  void _handleConnect(BuildContext context, WidgetRef ref, BleDeviceEntity device) {
    // Show confirmation dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.bluetooth,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Connect to Device'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect to this Forma device?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.fitness_center,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Signal: ${_getSignalStrengthText(device.rssi)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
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
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(deviceControllerProvider.notifier).connectToDevice(device);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  String _getSignalStrengthText(int rssi) {
    if (rssi >= BleConstants.excellentSignalThreshold) {
      return 'Excellent';
    } else if (rssi >= BleConstants.goodSignalThreshold) {
      return 'Good';
    } else if (rssi >= BleConstants.fairSignalThreshold) {
      return 'Fair';
    } else {
      return 'Weak';
    }
  }
}