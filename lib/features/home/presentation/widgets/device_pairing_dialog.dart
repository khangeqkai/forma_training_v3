import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/logger_service.dart';
import '../../../device/domain/entities/ble_device_entity.dart';
import '../../../device/presentation/controllers/device_controller.dart';

class DevicePairingDialog extends ConsumerStatefulWidget {
  const DevicePairingDialog({super.key});

  @override
  ConsumerState<DevicePairingDialog> createState() => _DevicePairingDialogState();
}

class _DevicePairingDialogState extends ConsumerState<DevicePairingDialog> {
  bool _isScanning = false;
  List<BleDeviceEntity> _foundDevices = [];
  String? _error;

  @override
  void dispose() {
    // Stop scanning when dialog is disposed
    if (_isScanning) {
      ref.read(deviceControllerProvider.notifier).stopScan();
    }
    super.dispose();
  }

  void _startScan() {
    setState(() {
      _isScanning = true;
      _error = null;
      _foundDevices.clear();
    });

    LoggerService.logUserAction(
      action: 'scan_started',
      feature: 'device_pairing_dialog',
      context: {
        'initiated_from': 'home_page_dialog',
        'user_intent': 'device_discovery',
      },
    );

    ref.read(deviceControllerProvider.notifier).startScan();
  }

  void _stopScan() {
    setState(() {
      _isScanning = false;
    });

    LoggerService.logUserAction(
      action: 'scan_stopped',
      feature: 'device_pairing_dialog',
      context: {
        'user_initiated': true,
        'devices_found': _foundDevices.length,
      },
    );

    ref.read(deviceControllerProvider.notifier).stopScan();
  }

  void _connectToDevice(BleDeviceEntity device) {
    // Stop scanning first
    _stopScan();

    // Close pairing dialog and connect directly
    Navigator.of(context).pop();
    ref.read(deviceControllerProvider.notifier).connectToDevice(device);
    
    LoggerService.logUserAction(
      action: 'device_connection_initiated',
      feature: 'device_pairing_dialog',
      context: {
        'device_name': device.name,
        'device_signal_strength': device.rssi,
        'connection_source': 'home_page_dialog',
        'connection_type': 'direct',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(deviceControllerProvider);
    
    // Update local state based on device state
    if (deviceState.isScanning != _isScanning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isScanning = deviceState.isScanning;
          });
        }
      });
    }

    // Update found devices
    final filteredDevices = ref.read(deviceControllerProvider.notifier).filteredDevices;
    if (filteredDevices.length != _foundDevices.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _foundDevices = List.from(filteredDevices);
          });
        }
      });
    }

    // Update error state
    if (deviceState.error != _error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _error = deviceState.error;
          });
        }
      });
    }

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.bluetooth,
            color: Theme.of(context).colorScheme.primary,
          ),
          AppSizedBox.widthSm,
          const Text('Pair Device'),
          const Spacer(),
          if (_isScanning)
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
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover and connect to your Forma training device.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            AppSizedBox.heightMd,

            // Scan button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isScanning ? _stopScan : _startScan,
                icon: Icon(
                  _isScanning ? Icons.stop : Icons.search,
                  size: AppIconSizes.medium,
                ),
                label: Text(_isScanning ? AppStrings.stopScanning : AppStrings.scanForDevicesButton),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isScanning 
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary,
                  foregroundColor: _isScanning 
                      ? Theme.of(context).colorScheme.onError
                      : Theme.of(context).colorScheme.onPrimary,
                  padding: AppEdgeInsets.verticalSm,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppBorderRadii.medium,
                  ),
                ),
              ),
            ),

            // Error display
            if (_error != null) ...[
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
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _error = null;
                        });
                        ref.read(deviceControllerProvider.notifier).clearError();
                      },
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        size: AppIconSizes.small,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                    ),
                  ],
                ),
              ),
            ],

            // Status text
            if (_isScanning) ...[
              AppSizedBox.heightSm,
              Row(
                children: [
                  Icon(
                    Icons.bluetooth_searching,
                    color: Theme.of(context).colorScheme.primary,
                    size: AppIconSizes.small,
                  ),
                  AppSizedBox.widthSm,
                  Text(
                    AppStrings.scanningForDevices,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],

            // Found devices
            if (_foundDevices.isNotEmpty) ...[
              AppSizedBox.heightMd,
              Text(
                '${_foundDevices.length} ${_foundDevices.length == 1 ? AppStrings.deviceFoundSingle : AppStrings.devicesFoundMultiple}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSizedBox.heightSm,
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _foundDevices.length,
                  separatorBuilder: (context, index) => AppSizedBox.heightSm,
                  itemBuilder: (context, index) {
                    final device = _foundDevices[index];
                    return Container(
                      padding: AppEdgeInsets.sm,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: AppBorderRadii.medium,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: AppEdgeInsets.sm,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: AppBorderRadii.small,
                            ),
                            child: Icon(
                              Icons.fitness_center,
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
                                  device.name,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${AppStrings.signal}: ${device.signalStrengthText}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSizedBox.widthSm,
                          ElevatedButton(
                            onPressed: () => _connectToDevice(device),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              minimumSize: Size.zero,
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppBorderRadii.small,
                              ),
                            ),
                            child: const Text(AppStrings.connect),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],

            // Permission status
            if (!deviceState.isBluetoothEnabled || 
                !deviceState.hasLocationPermission || 
                !deviceState.hasBluetoothPermission) ...[
              AppSizedBox.heightSm,
              Container(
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
                    if (!deviceState.isBluetoothEnabled)
                      Text(
                        '• ${AppStrings.bluetoothMustBeEnabled}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    if (!deviceState.hasBluetoothPermission)
                      Text(
                        '• ${AppStrings.bluetoothPermissionRequired}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    if (!deviceState.hasLocationPermission)
                      Text(
                        '• ${AppStrings.locationPermissionRequired}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_isScanning) {
              _stopScan();
            }
            Navigator.of(context).pop();
            
            LoggerService.logUserAction(
              action: 'dialog_dismissed',
              feature: 'device_pairing_dialog',
              context: {
                'was_scanning': _isScanning,
                'devices_found': _foundDevices.length,
              },
            );
          },
          child: const Text(AppStrings.close),
        ),
      ],
    );
  }
}