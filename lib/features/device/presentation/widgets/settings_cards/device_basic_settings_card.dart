import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'dart:typed_data';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../constants/gesture_profiles.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../domain/services/ble_config_parser_service.dart';
// import 'hall_sensor_settings_section.dart'; // Hidden - preserved for future use
import 'device_name_settings_section.dart';

class DeviceBasicSettingsCard extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final List<BleDeviceEntity> connectedDevices;
  final bool isOperating;
  final VoidCallback? onDeviceNameChanged;
  final VoidCallback? onDeviceConfigChanged;
  const DeviceBasicSettingsCard({
    super.key,
    required this.hasConnectedDevice,
    required this.connectedDevices,
    required this.isOperating,
    this.onDeviceNameChanged,
    this.onDeviceConfigChanged,
  });

  @override
  ConsumerState<DeviceBasicSettingsCard> createState() =>
      _DeviceBasicSettingsCardState();
}

class _DeviceBasicSettingsCardState extends ConsumerState<DeviceBasicSettingsCard> {
  int _selectedSleepTimeout = SleepTimeouts.defaultTimeout;
  

  @override
  void initState() {
    super.initState();
    
    // Schedule device config reading after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readDeviceConfiguration();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen for BLE testing state changes to update UI with device values
    ref.listen(bleTestingControllerProvider, (previous, next) {
      _updateValuesFromDevice(next);
    });

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, 16),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 16),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 24),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Expanded(
                      child: Text(
                        'Device Settings',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * 
                                   ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                    ),
                    // Connection status
                    _buildConnectionStatus(context),
                  ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Show device settings only when connected
                if (widget.hasConnectedDevice) ...[
                  // Device Name Section
                  DeviceNameSettingsSection(
                    hasConnectedDevice: widget.hasConnectedDevice,
                    isOperating: widget.isOperating,
                    connectedDevices: widget.connectedDevices,
                    onDeviceNameChanged: widget.onDeviceNameChanged,
                  ),
                  
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Sleep Timeout Section
                  _buildSleepTimeoutSection(context),
                  
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Firmware Version Section
                  _buildFirmwareVersionSection(context),
                ],
                
                // Hidden Hall Sensor Section - code preserved for future use
                // SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                // HallSensorSettingsSection(
                //   hasConnectedDevice: widget.hasConnectedDevice,
                //   isOperating: widget.isOperating,
                //   onConfigChanged: widget.onDeviceConfigChanged,
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionStatus(BuildContext context) {
    final isConnected = widget.hasConnectedDevice && widget.connectedDevices.isNotEmpty;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      ),
      decoration: BoxDecoration(
        color: isConnected
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, 12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
            size: ResponsiveUtils.responsiveIconSize(context, 16),
            color: isConnected
                ? Theme.of(context).colorScheme.onPrimaryContainer
                : Theme.of(context).colorScheme.onErrorContainer,
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            isConnected ? 'Connected' : 'No Device',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isConnected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onErrorContainer,
              fontSize: Theme.of(context).textTheme.labelSmall!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSleepTimeoutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sleep Timeout',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        DropdownButtonFormField<int>(
          initialValue: _selectedSleepTimeout,
          onChanged: widget.hasConnectedDevice && !widget.isOperating 
              ? (value) {
                  setState(() => _selectedSleepTimeout = value!);
                  _saveSleepTimeout();
                }
              : null,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            contentPadding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
          ),
          items: SleepTimeouts.options.map((option) {
            return DropdownMenuItem<int>(
              value: option.value,
              child: Text(
                option.key,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                           ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFirmwareVersionSection(BuildContext context) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final firmwareValue = testingState.characteristicValues[BleConstants.firmwareRevisionUuid];
    
    String displayVersion = 'Loading...';
    if (!widget.hasConnectedDevice) {
      displayVersion = 'No device connected';
    } else if (firmwareValue != null && firmwareValue.isNotEmpty && firmwareValue != 'Empty') {
      // Extract just the version string from the formatted value
      final parts = firmwareValue.split(' (hex:');
      displayVersion = parts.isNotEmpty ? parts[0] : firmwareValue;
    } else if (testingState.connectedDeviceId != null && !testingState.isLoading) {
      displayVersion = 'Unable to read';
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Firmware Version',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 8),
            ),
            color: Theme.of(context).colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
          ),
          child: Text(
            displayVersion,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: widget.hasConnectedDevice && displayVersion != 'Loading...' && displayVersion != 'Unable to read'
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
      ],
    );
  }
  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.errorContainer,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _saveSleepTimeout() async {
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    try {
      // Convert timeout value to single byte (device expects minutes as 1-30)
      final sleepTimeBytes = Uint8List(1);
      sleepTimeBytes[0] = _selectedSleepTimeout;
      
      // Write sleep timeout to BLE characteristic
      await controller.writeCharacteristicBytes(
        BleConstants.sleepTimeUuid,
        'Sleep Timeout',
        sleepTimeBytes,
      );
      
      _showSuccessMessage('Sleep timeout updated to $_selectedSleepTimeout minutes');
    } catch (e) {
      _showErrorMessage('Failed to update sleep timeout: $e');
    }
  }

  /// Read device configuration from BLE characteristics
  void _readDeviceConfiguration() {
    if (!widget.hasConnectedDevice) {
      return;
    }

    final testingState = ref.read(bleTestingControllerProvider);
    
    if (testingState.connectedDeviceId == null || testingState.isLoading) {
      // Retry after a delay if not ready
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _readDeviceConfiguration();
      });
      return;
    }
    
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    // Read all configuration characteristics relevant to this card
    controller.readCharacteristic(BleConstants.sleepTimeUuid, 'Sleep Time');
    controller.readCharacteristic(BleConstants.hallSensorConfigUuid, 'Hall Sensor Config');
    controller.readCharacteristic(BleConstants.firmwareRevisionUuid, 'Firmware Revision');
  }

  /// Update UI values when device configuration is read
  void _updateValuesFromDevice(dynamic testingState) {
    // Update sleep timeout from device
    final sleepTimeValue = testingState.characteristicValues[BleConstants.sleepTimeUuid];
    if (sleepTimeValue != null && sleepTimeValue.isNotEmpty && sleepTimeValue != 'Empty') {
      final minutes = BleConfigParserService.parseSleepTimeString(sleepTimeValue);
      if (minutes != null && minutes != _selectedSleepTimeout) {
        setState(() {
          _selectedSleepTimeout = minutes.round();
        });
      }
    }

  }

}