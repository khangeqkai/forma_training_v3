import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../device/domain/entities/ble_device_entity.dart';
import '../../../device/presentation/controllers/device_controller.dart';

class DevicePairingDialog extends ConsumerStatefulWidget {
  const DevicePairingDialog({super.key});

  @override
  ConsumerState<DevicePairingDialog> createState() =>
      _DevicePairingDialogState();
}

class _DevicePairingDialogState extends ConsumerState<DevicePairingDialog> {
  bool _isScanning = false;
  List<BleDeviceEntity> _foundDevices = [];
  String? _error;
  String? _connectingDeviceId;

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

    ref.read(deviceControllerProvider.notifier).startScan();
  }

  void _stopScan() {
    setState(() {
      _isScanning = false;
    });

    ref.read(deviceControllerProvider.notifier).stopScan();
  }

  void _connectToDevice(BleDeviceEntity device) async {
    // Set connecting state for this device FIRST (don't stop scanning yet)
    setState(() {
      _connectingDeviceId = device.id;
    });

    // Start connection without awaiting - let device controller handle it
    ref.read(deviceControllerProvider.notifier).connectToDevice(device);
    
    // Stop scanning AFTER connection starts (so devices stay visible during connection)
    _stopScan();
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(deviceControllerProvider);

    // Close dialog when connection succeeds
    if (_connectingDeviceId != null && 
        deviceState.selectedDevice?.id == _connectingDeviceId &&
        deviceState.connectionStep == BleConnectionStep.connected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Stop scanning and clear connecting state before closing dialog
          if (_isScanning) {
            _stopScan();
          }
          setState(() {
            _connectingDeviceId = null;
          });
          Navigator.of(context).pop();
        }
      });
    }

    // Clear connecting state if connection failed or cancelled
    if (_connectingDeviceId != null && 
        deviceState.connectionStep == BleConnectionStep.error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _connectingDeviceId = null;
          });
        }
      });
    }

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

    // Update found devices - get filtered devices through provider
    // Don't update device list if we're connecting to preserve loading state
    final filteredDevices = ref.watch(filteredDevicesProvider);
    if (_connectingDeviceId == null &&
        (filteredDevices.length != _foundDevices.length || 
         !_foundDevices.every((device) => filteredDevices.contains(device)))) {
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
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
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
                label: Text(_isScanning
                    ? AppStrings.stopScanning
                    : AppStrings.scanForDevicesButton),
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
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _error = null;
                        });
                        ref
                            .read(deviceControllerProvider.notifier)
                            .clearError();
                      },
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
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.2),
                        ),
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                Text(
                                  '${AppStrings.signal}: ${device.signalStrengthText}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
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
                          ElevatedButton(
                            onPressed: (_connectingDeviceId == device.id || 
                                       (deviceState.connectionStep == BleConnectionStep.connecting && 
                                        deviceState.connectingDevice?.id == device.id))
                                ? null 
                                : () => _connectToDevice(device),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              minimumSize: Size.zero,
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppBorderRadii.small,
                              ),
                            ),
                            child: (_connectingDeviceId == device.id || 
                                   (deviceState.connectionStep == BleConnectionStep.connecting && 
                                    deviceState.connectingDevice?.id == device.id))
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
                                : const Text(AppStrings.connect),
                          ),
                        ],
                      ),
                    );
                  },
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
            // Clear connecting state when manually closing
            if (_connectingDeviceId != null) {
              setState(() {
                _connectingDeviceId = null;
              });
            }
            Navigator.of(context).pop();
          },
          child: const Text(AppStrings.close),
        ),
      ],
    );
  }
}
