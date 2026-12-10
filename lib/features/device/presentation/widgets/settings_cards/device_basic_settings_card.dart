import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';
import '../../../constants/gesture_profiles.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../domain/services/ble_config_parser_service.dart';
// import 'hall_sensor_settings_section.dart'; // Hidden - preserved for future use
import 'device_name_settings_section.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../device_strings.dart';
import '../../../../../core/services/snackbar_service.dart';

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
  /// The sleep timeout the device reported, shown even when it is not one of
  /// [SleepTimeouts.options] (a device may hold 1 or 2 minutes). Null until
  /// the device has answered: nothing is shown as the device's value before.
  int? _deviceSleepTimeout;

  /// The device whose settings were already requested. The reads start once
  /// the testing controller is ready for that device, and again for a new
  /// device or after the device was gone.
  String? _readRequestedFor;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateValuesFromDevice(ref.read(bleTestingControllerProvider));
      _readWhenReady();
    });
  }

  /// The device these settings are for: the first connected one.
  String? get _targetDeviceId =>
      widget.connectedDevices.isEmpty ? null : widget.connectedDevices.first.id;

  @override
  void didUpdateWidget(DeviceBasicSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.connectedDevices.isEmpty
        ? null
        : oldWidget.connectedDevices.first.id;
    if (oldId != _targetDeviceId || !widget.hasConnectedDevice) {
      // Another device (or none) is shown: its values replace the old ones
      _deviceSleepTimeout = null;
      _readRequestedFor = null;
    }
    // The page may become ready on this very update
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateValuesFromDevice(ref.read(bleTestingControllerProvider));
      _readWhenReady();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen for BLE testing state changes to update UI with device values
    ref.listen(bleTestingControllerProvider, (previous, next) {
      _updateValuesFromDevice(next);
      // The testing controller may just have become ready for this device
      _readWhenReady();
    });

    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.md,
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
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.deviceSettings,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (widget.hasConnectedDevice)
                            Text(
                              DeviceStrings.deviceNamed(
                                  widget.connectedDevices.first.name),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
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
            ? AppColors.backgroundTop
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
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
            color: isConnected
                ? Theme.of(context).colorScheme.onPrimaryContainer
                : Theme.of(context).colorScheme.onErrorContainer,
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            isConnected ? 'Connected' : 'No Device',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isConnected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSleepTimeoutSection(BuildContext context) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final theme = Theme.of(context);
    final current = _deviceSleepTimeout;
    final unreadable = current == null &&
        (testingState.connectionError != null ||
            testingState.operationErrors[BleConstants.sleepTimeUuid] != null ||
            (testingState.characteristicValues[BleConstants.sleepTimeUuid] !=
                    null &&
                testingState.readingStates[BleConstants.sleepTimeUuid] != true));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DeviceStrings.sleepTimeout,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        if (current == null)
          Row(
            children: [
              Expanded(
                child: Text(
                  unreadable
                      ? DeviceStrings.sleepTimeoutUnreadable
                      : DeviceStrings.readingValue,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: unreadable
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (unreadable)
                TextButton(
                  onPressed: _retryRead,
                  child: const Text(DeviceStrings.retryRead),
                ),
            ],
          )
        else
          DropdownButtonFormField<int>(
            key: ValueKey(current),
            initialValue: current,
            onChanged: widget.hasConnectedDevice && !widget.isOperating
                ? (value) {
                    if (value != null) _saveSleepTimeout(value);
                  }
                : null,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              contentPadding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              ),
            ),
            items: SleepTimeouts.itemsWith(current).map((option) {
              return DropdownMenuItem<int>(
                value: option.value,
                child: Text(
                  option.key,
                  style: theme.textTheme.bodyMedium,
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
    
    String displayVersion = DeviceStrings.readingValue;
    if (!widget.hasConnectedDevice) {
      displayVersion = 'No device connected';
    } else if (firmwareValue != null && firmwareValue.isNotEmpty && firmwareValue != 'Empty') {
      // Extract just the version string from the formatted value
      final parts = firmwareValue.split(' (hex:');
      displayVersion = parts.isNotEmpty ? parts[0] : firmwareValue;
    } else if (testingState.connectionError != null ||
        testingState.operationErrors[BleConstants.firmwareRevisionUuid] !=
            null ||
        firmwareValue == 'Empty') {
      displayVersion = DeviceStrings.unableToRead;
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DeviceStrings.firmwareVersion,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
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
              color: Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30),
            ),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 8),
            ),
            color: Theme.of(context).colorScheme.surfaceContainerLow.withValues(alpha: AppOpacity.x50),
          ),
          child: Text(
            displayVersion,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: widget.hasConnectedDevice && displayVersion != DeviceStrings.readingValue && displayVersion != DeviceStrings.unableToRead
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
  void _showSuccessMessage(String message) {
    if (mounted) {
      SnackBarService.showSuccess(context, message);
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      SnackBarService.showError(context, message);
    }
  }

  void _saveSleepTimeout(int minutes) async {
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    try {
      // Convert timeout value to single byte (device expects minutes as 1-30)
      final sleepTimeBytes = Uint8List(1);
      sleepTimeBytes[0] = minutes;
      
      // Write sleep timeout to BLE characteristic
      await controller.writeCharacteristicBytes(
        BleConstants.sleepTimeUuid,
        'Sleep Timeout',
        sleepTimeBytes,
        deviceId: _targetDeviceId,
      );

      if (mounted) setState(() => _deviceSleepTimeout = minutes);
      _showSuccessMessage('Sleep timeout updated to $minutes minutes');
    } catch (e) {
      _showErrorMessage('Failed to update sleep timeout: $e');
    }
  }

  void _retryRead() {
    _readRequestedFor = null;
    _readWhenReady();
  }

  /// Reads this card's characteristics once the testing controller is ready
  /// for the shown device. Called whenever one of the conditions may have
  /// changed (device list, testing state), so it never depends on which event
  /// came first. Reads once per device until the device is gone or retried.
  void _readWhenReady() {
    final deviceId = _targetDeviceId;
    if (!widget.hasConnectedDevice || deviceId == null) {
      _readRequestedFor = null;
      return;
    }
    if (_readRequestedFor == deviceId) return;

    final testingState = ref.read(bleTestingControllerProvider);
    if (testingState.connectedDeviceId != deviceId || testingState.isLoading) {
      return;
    }
    _readRequestedFor = deviceId;

    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    // Read all configuration characteristics relevant to this card
    controller.readCharacteristic(BleConstants.sleepTimeUuid, 'Sleep Time',
        deviceId: deviceId);
    controller.readCharacteristic(
        BleConstants.hallSensorConfigUuid, 'Hall Sensor Config',
        deviceId: deviceId);
    controller.readCharacteristic(
        BleConstants.firmwareRevisionUuid, 'Firmware Revision',
        deviceId: deviceId);
  }

  /// Update UI values when device configuration is read
  void _updateValuesFromDevice(dynamic testingState) {
    // Update sleep timeout from device
    final sleepTimeValue = testingState.characteristicValues[BleConstants.sleepTimeUuid];
    if (sleepTimeValue != null && sleepTimeValue.isNotEmpty && sleepTimeValue != 'Empty') {
      final minutes = BleConfigParserService.parseSleepTimeString(sleepTimeValue);
      if (minutes != null && minutes.round() != _deviceSleepTimeout) {
        setState(() {
          _deviceSleepTimeout = minutes.round();
        });
      }
    }

  }

}