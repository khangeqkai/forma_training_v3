import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ble_constants.dart';
import '../controllers/ble_testing_controller.dart';
import '../controllers/device_controller.dart';
import 'ble_testing_header_widget.dart';
import 'ble_service_section_widget.dart';
import 'ble_configuration_controls_widget.dart';
import '../../../../core/theme/app_theme.dart';

class BleTestingWidget extends ConsumerWidget {
  const BleTestingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch both device connection state and testing controller state
    final deviceState = ref.watch(deviceControllerProvider);
    final testingState = ref.watch(bleTestingControllerProvider);
    final connectedDevices = deviceState.connectedDevices;

    // Check if testing controller has an active device connection
    final hasTestingDevice = testingState.connectedDeviceId != null;
    final hasConnectedDevice = connectedDevices.isNotEmpty && hasTestingDevice;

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

    // Also check if we have connected devices but no testing device initialized
    // This handles cases where the testing tab is opened after device connection
    if (connectedDevices.isNotEmpty && !hasTestingDevice) {
      // Schedule initialization for next frame to avoid build-time state changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check if widget is still mounted before using ref
        if (context.mounted &&
            connectedDevices.isNotEmpty &&
            testingState.connectedDeviceId == null) {
          ref
              .read(bleTestingControllerProvider.notifier)
              .initializeWithDevice(connectedDevices.first.id);
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Connection Status
            BleTestingHeaderWidget(
              hasConnectedDevice: hasConnectedDevice,
              hasTestingDevice: hasTestingDevice,
              connectedDevices: connectedDevices,
            ),
            const SizedBox(height: AppSpacing.md),

            // Show static characteristics only when no discovery has happened
            if (testingState.discoveredCharacteristics.isEmpty &&
                !testingState.isDiscovering) ...[
              // Standard BLE Service Section
              BleServiceSectionWidget(
                hasConnectedDevice: hasConnectedDevice,
                title: 'Standard BLE Characteristics (Static)',
                description:
                    'Standard Bluetooth characteristics - these may not exist on your device',
                serviceUuid: 'Standard BLE Services',
                characteristics: const [
                  CharacteristicInfo(
                    uuid: BleConstants.batteryLevelUuid,
                    name: 'Battery Level',
                    description: 'Device battery level percentage (0-100%)',
                    canRead: true,
                    canWrite: false,
                  ),
                  CharacteristicInfo(
                    uuid: BleConstants.deviceNameUuid,
                    name: 'Device Name',
                    description: 'BLE device name identifier',
                    canRead: true,
                    canWrite: true,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Custom Management Service Section
              BleServiceSectionWidget(
                hasConnectedDevice: hasConnectedDevice,
                title: 'Custom Management Characteristics (Static)',
                description:
                    'Device-specific management characteristics - these may not exist on your device',
                serviceUuid: 'Custom Management Service',
                characteristics: const [
                  CharacteristicInfo(
                    uuid: BleConstants.nameChangeUuid,
                    name: 'Name Change',
                    description: 'Change device display name',
                    canRead: true,
                    canWrite: true,
                  ),
                  CharacteristicInfo(
                    uuid: BleConstants.sleepTimeUuid,
                    name: 'Sleep Time',
                    description: 'Configure device sleep/idle timeout',
                    canRead: true,
                    canWrite: true,
                  ),
                ],
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            // Configuration Controls Section
            BleConfigurationControlsWidget(
              hasConnectedDevice: hasConnectedDevice,
            ),
          ],
        ),
      ),
    );
  }
}
