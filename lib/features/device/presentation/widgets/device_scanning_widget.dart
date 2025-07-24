import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/entities/device_connection_state.dart';
import '../controllers/device_controller.dart';

class DeviceScanningWidget extends ConsumerStatefulWidget {
  const DeviceScanningWidget({super.key});

  @override
  ConsumerState<DeviceScanningWidget> createState() =>
      _DeviceScanningWidgetState();
}

class _DeviceScanningWidgetState extends ConsumerState<DeviceScanningWidget> {
  List<BleDeviceEntity> _filteredDevices = [];
  BleDeviceEntity? _bestDevice;

  void _updateFilteredDevices() {
    final controller = ref.read(deviceControllerProvider.notifier);
    _filteredDevices = controller.filteredDevices;
    _bestDevice = controller.bestDevice;
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(deviceControllerProvider);

    // Update filtered devices when device state changes
    _updateFilteredDevices();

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
                AppStrings.formaDeviceScanner,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (deviceState.isScanning)
                SizedBox(
                  width: AppIconSizes.medium,
                  height: AppIconSizes.medium,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          AppSizedBox.heightSm,

          // Status indicator
          _buildStatusIndicator(context, deviceState),

          AppSizedBox.heightMd,

          // Scan button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: deviceState.isScanning
                  ? () => ref.read(deviceControllerProvider.notifier).stopScan()
                  : () =>
                      ref.read(deviceControllerProvider.notifier).startScan(),
              icon: Icon(
                deviceState.isScanning ? Icons.stop : Icons.search,
                size: AppIconSizes.medium,
              ),
              label: Text(deviceState.isScanning
                  ? AppStrings.stopScanning
                  : AppStrings.scanForDevicesButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: deviceState.isScanning
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                foregroundColor: deviceState.isScanning
                    ? Theme.of(context).colorScheme.onError
                    : Theme.of(context).colorScheme.onPrimary,
                padding: AppEdgeInsets.verticalSm,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppBorderRadii.medium,
                ),
              ),
            ),
          ),

          // Error message
          if (deviceState.error != null) ...[
            AppSizedBox.heightSm,
            Container(
              padding: AppEdgeInsets.sm,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: AppBorderRadii.medium,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    size: AppIconSizes.medium,
                  ),
                  AppSizedBox.widthSm,
                  Expanded(
                    child: Text(
                      deviceState.error ?? 'Unknown error occurred',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onErrorContainer,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref
                        .read(deviceControllerProvider.notifier)
                        .clearError(),
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      size: AppIconSizes.small,
                    ),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 24, minHeight: 24),
                  ),
                ],
              ),
            ),
          ],

          // Found devices section
          if (_filteredDevices.isNotEmpty) ...[
            AppSizedBox.heightMd,
            _buildFoundDevicesSection(context, deviceState),
          ],

          // Permission status
          if (!deviceState.isBluetoothEnabled ||
              !deviceState.hasLocationPermission ||
              !deviceState.hasBluetoothPermission) ...[
            AppSizedBox.heightSm,
            _buildPermissionStatus(context, deviceState),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(
      BuildContext context, DeviceConnectionState deviceState) {
    String statusText;
    Color statusColor;
    IconData statusIcon;

    switch (deviceState.scanState) {
      case BleScanState.idle:
        statusText = AppStrings.readyToScan;
        statusColor =
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
        statusIcon = Icons.bluetooth_searching;
        break;
      case BleScanState.scanning:
        statusText = AppStrings.scanningForDevices;
        statusColor = Theme.of(context).colorScheme.primary;
        statusIcon = Icons.bluetooth_searching;
        break;
      case BleScanState.found:
        final deviceCount = _filteredDevices.length;
        statusText =
            '$deviceCount ${deviceCount == 1 ? AppStrings.deviceFoundSingle : AppStrings.devicesFoundMultiple}';
        statusColor = Theme.of(context).colorScheme.primary;
        statusIcon = Icons.bluetooth_connected;
        break;
      case BleScanState.error:
        statusText = AppStrings.scanFailed;
        statusColor = Theme.of(context).colorScheme.error;
        statusIcon = Icons.bluetooth_disabled;
        break;
    }

    return Row(
      children: [
        Icon(
          statusIcon,
          color: statusColor,
          size: AppIconSizes.small,
        ),
        AppSizedBox.widthSm,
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

  Widget _buildPermissionStatus(
      BuildContext context, DeviceConnectionState deviceState) {
    final List<String> missingPermissions = [];

    if (!deviceState.isBluetoothEnabled) {
      missingPermissions.add(AppStrings.bluetoothMustBeEnabled);
    }
    if (!deviceState.hasBluetoothPermission) {
      missingPermissions.add(AppStrings.bluetoothPermissionRequired);
    }
    if (!deviceState.hasLocationPermission) {
      missingPermissions.add(AppStrings.locationPermissionRequired);
    }

    return Container(
      padding: AppEdgeInsets.sm,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: AppBorderRadii.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                size: AppIconSizes.small,
              ),
              AppSizedBox.widthSm,
              Text(
                AppStrings.setupRequired,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          AppSizedBox.heightSm,
          ...missingPermissions.map((permission) => Padding(
                padding: const EdgeInsets.only(
                    left: AppSpacing.lg, bottom: AppSpacing.xs),
                child: Text(
                  '• $permission',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFoundDevicesSection(
      BuildContext context, DeviceConnectionState deviceState) {
    if (_filteredDevices.isEmpty || _bestDevice == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.large,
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
                size: AppIconSizes.medium,
              ),
              AppSizedBox.widthSm,
              Text(
                AppStrings.formaDeviceFound,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          AppSizedBox.heightSm,
          Container(
            padding: AppEdgeInsets.sm,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: AppBorderRadii.medium,
            ),
            child: Row(
              children: [
                Container(
                  padding: AppEdgeInsets.sm,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    borderRadius: AppBorderRadii.small,
                  ),
                  child: Icon(
                    Icons.bluetooth,
                    color: Theme.of(context).colorScheme.primary,
                    size: AppIconSizes.small,
                  ),
                ),
                AppSizedBox.widthSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _bestDevice?.name ?? 'Unknown Device',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${AppStrings.signal}: ${_bestDevice != null ? _getSignalStrengthText(_bestDevice!) : 'N/A'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),
                ),
                AppSizedBox.widthSm,
                _buildConnectButton(context, ref, _bestDevice!, deviceState),
              ],
            ),
          ),
          if (_filteredDevices.length > 1) ...[
            AppSizedBox.heightSm,
            Text(
              '${_filteredDevices.length - 1} ${_filteredDevices.length > 2 ? AppStrings.otherDevicesFoundMultiple : AppStrings.otherDevicesFound}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context, WidgetRef ref,
      BleDeviceEntity device, DeviceConnectionState deviceState) {
    final isConnecting = deviceState.connectingDevice?.id == device.id;
    final isConnected = device.isConnected;

    if (isConnected) {
      return Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: AppBorderRadii.small,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
              size: AppIconSizes.small,
            ),
            AppSizedBox.widthXs,
            Text(
              AppStrings.connected,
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
      onPressed:
          isConnecting ? null : () => _handleConnect(context, ref, device),
      icon: isConnecting
          ? SizedBox(
              width: AppIconSizes.small,
              height: AppIconSizes.small,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          : const Icon(Icons.link, size: AppIconSizes.small),
      label: Text(isConnecting ? AppStrings.connecting : AppStrings.connect),
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        minimumSize: Size.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: AppBorderRadii.small,
        ),
      ),
    );
  }

  void _handleConnect(
      BuildContext context, WidgetRef ref, BleDeviceEntity device) {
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
            AppSizedBox.widthSm,
            const Text(AppStrings.connectToDevice),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.connectToThisDevice,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            AppSizedBox.heightMd,
            Container(
              padding: AppEdgeInsets.sm,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: AppBorderRadii.medium,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.fitness_center,
                    color: Theme.of(context).colorScheme.primary,
                    size: AppIconSizes.medium,
                  ),
                  AppSizedBox.widthSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          '${AppStrings.signal}: ${_getSignalStrengthText(device)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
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
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref
                  .read(deviceControllerProvider.notifier)
                  .connectToDevice(device);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: const Text(AppStrings.connect),
          ),
        ],
      ),
    );
  }

  String _getSignalStrengthText(BleDeviceEntity device) {
    // Use domain logic from entity extension
    return device.signalStrengthText;
  }
}
