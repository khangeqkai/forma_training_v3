import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/gesture_profiles.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/ble_testing_state.dart';
import '../controllers/ble_testing_controller.dart';
import '../controllers/device_controller.dart';
import '../controllers/ota_controller.dart';
import 'settings_cards/device_basic_settings_card.dart';
// import 'settings_cards/gesture_profile_selector_card.dart'; // Hidden - preserved for future use
import 'firmware_update_card.dart';
import 'ota_progress_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

/// Intuitive device settings interface replacing the technical BLE testing widget
/// Provides user-friendly controls for device configuration with preset profiles
class DeviceSettingsWidget extends ConsumerStatefulWidget {
  const DeviceSettingsWidget({super.key});

  @override
  ConsumerState<DeviceSettingsWidget> createState() => _DeviceSettingsWidgetState();
}

class _DeviceSettingsWidgetState extends ConsumerState<DeviceSettingsWidget> {
  GestureProfile? _currentGestureProfile;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDeviceSettings();
    });
  }


  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(deviceControllerProvider);
    final testingState = ref.watch(bleTestingControllerProvider);
    final connectedDevices = deviceState.connectedDevices;

    // Check if testing controller has an active device connection
    // The page is for the first connected device; the shared BLE connection
    // must be pointed at that one, not whichever device was set up last
    final hasTestingDevice = connectedDevices.isNotEmpty &&
        testingState.connectedDeviceId == connectedDevices.first.id;
    final hasConnectedDevice = connectedDevices.isNotEmpty && hasTestingDevice;
    final isOperating = testingState.writingStates.values.any((writing) => writing);

    // Auto-initialize testing controller with first connected device
    ref.listen(deviceControllerProvider, (previous, next) {
      if (next.connectedDevices.isNotEmpty &&
          (previous?.connectedDevices.isEmpty ?? true)) {
        // A device just connected, initialize testing
        final device = next.connectedDevices.first;
        ref
            .read(bleTestingControllerProvider.notifier)
            .initializeWithDevice(device.id);
      }
    });

    // Listen for testing state changes to update current profile
    ref.listen(bleTestingControllerProvider, (previous, next) {
      _updateCurrentProfileFromDevice(next);
    });

    // Listen for OTA progress dialog state
    ref.listen(otaControllerProvider, (previous, next) {
      if (next.showProgress && (previous?.showProgress != true)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showOtaProgressDialog();
        });
      }
    });

    // Also check if we have connected devices but the testing controller is
    // not set up for the one shown (a failed set-up is not retried here)
    if (connectedDevices.isNotEmpty &&
        !hasTestingDevice &&
        !testingState.isLoading &&
        testingState.connectionError == null) {
      // Schedule initialization for next frame to avoid build-time state changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && connectedDevices.isNotEmpty) {
          ref
              .read(bleTestingControllerProvider.notifier)
              .initializeWithDevice(connectedDevices.first.id);
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection status and basic info (no need for complex header)
            if (!hasConnectedDevice) _buildNoDeviceMessage(context),
            
            // Device Basic Settings Card
            DeviceBasicSettingsCard(
              hasConnectedDevice: hasConnectedDevice,
              connectedDevices: connectedDevices,
              isOperating: isOperating,
              onDeviceNameChanged: _onDeviceConfigChanged,
            ),
            
            // Hidden Gesture Profile Selector Card - code preserved for future use
            // SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            // GestureProfileSelectorCard(
            //   hasConnectedDevice: hasConnectedDevice,
            //   isOperating: isOperating,
            //   currentProfile: _currentGestureProfile,
            //   onProfileChanged: _onProfileChanged,
            // ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Firmware Update Card
            if (hasConnectedDevice)
              FirmwareUpdateCard(
                connectedDevice: null, // Let FirmwareUpdateCard handle device retrieval internally
                currentFirmwareVersion: _getCurrentFirmwareVersion(testingState),
                currentVersionUnreadable:
                    _isFirmwareVersionUnreadable(testingState),
                hardwareVersion: 'FormaDueV3',
              ),
            
            // Extra bottom padding for better scrolling
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDeviceMessage(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, 12),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: AppOpacity.x30),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DeviceStrings.noDeviceConnected,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Text(
                  DeviceStrings.pairDeviceToConfigure,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _initializeDeviceSettings() {
    // Initialize settings from device if connected
    final deviceState = ref.read(deviceControllerProvider);
    if (deviceState.connectedDevices.isNotEmpty) {
      final device = deviceState.connectedDevices.first;
      ref
          .read(bleTestingControllerProvider.notifier)
          .initializeWithDevice(device.id);
    }
  }

  void _updateCurrentProfileFromDevice(dynamic testingState) {
    // Try to determine current profile from device configuration
    // This would read the current gesture configuration and match it to a profile
    
    // For now, set to default if not already set
    if (_currentGestureProfile == null) {
      setState(() {
        _currentGestureProfile = GestureProfiles.defaultProfile;
      });
    }
  }


  void _onDeviceConfigChanged() {
    // Handle device configuration changes (name, sleep timeout, etc.)
    setState(() {
      // Device config changed
    });
  }

  // Helper methods for OTA functionality
  
  // Helper method removed - device retrieval handled by FirmwareUpdateCard internally

  /// Get current firmware version from connected device
  String? _getCurrentFirmwareVersion(BleTestingState testingState) {
    final firmwareValue =
        testingState.characteristicValues[BleConstants.firmwareRevisionUuid];

    if (firmwareValue != null && firmwareValue.isNotEmpty && firmwareValue != 'Empty') {
      // Extract just the version string from the formatted value (remove hex part)
      final parts = firmwareValue.split(' (hex:');
      return parts.isNotEmpty ? parts[0] : firmwareValue;
    }

    return null;
  }

  /// The version read finished without a version: it failed or came back empty.
  bool _isFirmwareVersionUnreadable(BleTestingState testingState) {
    if (_getCurrentFirmwareVersion(testingState) != null) return false;
    if (testingState.connectionError != null) return true;
    if (testingState.readingStates[BleConstants.firmwareRevisionUuid] == true) {
      return false;
    }
    return testingState.operationErrors[BleConstants.firmwareRevisionUuid] !=
            null ||
        testingState.characteristicValues[BleConstants.firmwareRevisionUuid] ==
            'Empty';
  }

  /// Show OTA progress dialog
  void _showOtaProgressDialog() {
    if (!mounted) return;
    
    OtaProgressDialog.show(
      context,
      onCancel: () {
        // Handle dialog cancellation
        ref.read(otaControllerProvider.notifier).hideProgress();
      },
    );
  }

}