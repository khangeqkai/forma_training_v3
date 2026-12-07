import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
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
  bool _isDisposed = false;

  /// Web only: the device picked in the browser's Bluetooth list that this
  /// dialog already started connecting to. Picking it there is the user's
  /// choice, so the dialog connects without a second tap; remembering the id
  /// stops a failed connection from being retried on every rebuild.
  String? _autoConnectedDeviceId;

  @override
  void dispose() {
    // Stop scanning when dialog is disposed (before marking as disposed)
    if (_isScanning) {
      try {
        ref.read(deviceControllerProvider.notifier).stopScan();
      } catch (e) {
        // Ref is no longer valid, which is expected during disposal
      }
    }
    _isDisposed = true;
    super.dispose();
  }

  void _startScan() {
    setState(() {
      _isScanning = true;
      _error = null;
      _foundDevices.clear();
      _autoConnectedDeviceId = null;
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
        if (mounted && !_isDisposed) {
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
        if (mounted && !_isDisposed) {
          setState(() {
            _connectingDeviceId = null;
          });
        }
      });
    }

    // Update local state based on device state
    if (deviceState.isScanning != _isScanning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDisposed) {
          setState(() {
            _isScanning = deviceState.isScanning;
          });
        }
      });
    }

    // Update found devices - get filtered devices through provider
    // Don't update device list if we're connecting to preserve loading state
    final filteredDevices = ref.watch(filteredDevicesProvider);
    if (_connectingDeviceId == null) {
      // Check if device IDs have changed to prevent unnecessary rebuilds
      final currentIds = _foundDevices.map((d) => d.id).toSet();
      final newIds = filteredDevices.map((d) => d.id).toSet();

      if (currentIds.length != newIds.length || !currentIds.containsAll(newIds)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isDisposed) {
            setState(() {
              _foundDevices = List.from(filteredDevices);
            });
          }
        });
      }

      if (kIsWeb &&
          filteredDevices.length == 1 &&
          _autoConnectedDeviceId != filteredDevices.single.id) {
        final pickedDevice = filteredDevices.single;
        _autoConnectedDeviceId = pickedDevice.id;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isDisposed) {
            _connectToDevice(pickedDevice);
          }
        });
      }
    }

    // Update error state
    if (deviceState.error != _error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDisposed) {
          setState(() {
            _error = deviceState.error;
          });
        }
      });
    }

    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with Bluetooth Icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.primary.withValues(alpha: 0.2),
                                colorScheme.secondaryContainer.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.bluetooth,
                            color: colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                        if (_isScanning) ...[
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Pair Device',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Description
                    Text(
                      'Discover and connect to your Forma training device.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Content Area
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Scan button
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _isScanning ? _stopScan : _startScan,
                                icon: Icon(
                                  _isScanning ? Icons.stop : Icons.search,
                                  size: ResponsiveUtils.responsiveIconSize(context, 20),
                                ),
                                label: Text(_isScanning
                                    ? AppStrings.stopScanning
                                    : AppStrings.scanForDevicesButton),
                                style: FilledButton.styleFrom(
                                  backgroundColor: _isScanning
                                      ? colorScheme.error
                                      : colorScheme.primary,
                                  foregroundColor: _isScanning
                                      ? colorScheme.onError
                                      : colorScheme.onPrimary,
                                  padding: EdgeInsets.symmetric(
                                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                                  ),
                                ),
                              ),
                            ),

                            // Error display
                            if (_error != null) ...[
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                decoration: BoxDecoration(
                                  color: colorScheme.errorContainer.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: colorScheme.error.withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: colorScheme.error,
                                      size: 20,
                                    ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                    Expanded(
                                      child: Text(
                                        _error!,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onErrorContainer,
                                          fontWeight: FontWeight.w500,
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
                                        color: colorScheme.onErrorContainer,
                                        size: 20,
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
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bluetooth_searching,
                                    color: colorScheme.primary,
                                    size: ResponsiveUtils.responsiveIconSize(context, 16),
                                  ),
                                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                  Text(
                                    AppStrings.scanningForDevices,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            // Found devices
                            if (_foundDevices.isNotEmpty) ...[
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                              Text(
                                '${_foundDevices.length} ${_foundDevices.length == 1 ? AppStrings.deviceFoundSingle : AppStrings.devicesFoundMultiple}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 200),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: _foundDevices.length,
                                  separatorBuilder: (context, index) => 
                                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                  itemBuilder: (context, index) {
                                    final device = _foundDevices[index];
                                    final isConnecting = _connectingDeviceId == device.id ||
                                                       (deviceState.connectionStep == BleConnectionStep.connecting &&
                                                        deviceState.connectingDevice?.id == device.id);

                                    return Container(
                                      key: ValueKey(device.id), // Stable key prevents list jumping
                                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            colorScheme.primary.withValues(alpha: 0.05),
                                            colorScheme.secondary.withValues(alpha: 0.05),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: colorScheme.primary.withValues(alpha: 0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          // Device name row
                                          Text(
                                            device.name,
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.onSurface,
                                              fontSize: (Theme.of(context).textTheme.bodyLarge?.fontSize ?? 16) *
                                                  ResponsiveUtils.responsiveFontScale(context),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          
                                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                                          
                                          // Connect button row
                                          SizedBox(
                                            width: double.infinity,
                                            child: FilledButton(
                                              onPressed: isConnecting ? null : () => _connectToDevice(device),
                                              style: FilledButton.styleFrom(
                                                backgroundColor: colorScheme.primary,
                                                foregroundColor: colorScheme.onPrimary,
                                                padding: EdgeInsets.symmetric(
                                                  vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                                                ),
                                              ),
                                              child: isConnecting
                                                  ? SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                                                      ),
                                                    )
                                                  : const Text(AppStrings.connect),
                                            ),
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
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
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
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                          ),
                        ),
                        child: const Text(AppStrings.close),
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
