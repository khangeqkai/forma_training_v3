import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../core/ble_constants.dart';
import '../controllers/ble_testing_controller.dart';
import '../../domain/entities/ble_testing_state.dart';
import '../../domain/services/ble_config_parser_service.dart';
import 'config_sections/device_name_config_widget.dart';
import 'config_sections/sleep_time_config_widget.dart';
import 'config_sections/gesture_config_widget.dart';
import 'config_sections/hall_sensor_config_widget.dart';

/// Main widget for BLE device configuration controls
/// Refactored into smaller components to comply with 550-line limit
class BleConfigurationControlsWidget extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;

  const BleConfigurationControlsWidget({
    super.key,
    required this.hasConnectedDevice,
  });

  @override
  ConsumerState<BleConfigurationControlsWidget> createState() =>
      _BleConfigurationControlsWidgetState();
}

class _BleConfigurationControlsWidgetState
    extends ConsumerState<BleConfigurationControlsWidget> {
  
  // Global keys to access child widget methods
  final _sleepTimeKey = GlobalKey();
  final _gestureConfigKey = GlobalKey();
  final _hallSensorConfigKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readDeviceConfiguration();
    });
  }

  @override
  Widget build(BuildContext context) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final isOperating = testingState.writingStates.values.any((writing) => writing);
    
    // Listen for changes in characteristic values and update UI accordingly
    ref.listen(bleTestingControllerProvider, (previous, next) {
      _updateValuesFromDevice(next);
      
      // If device just got connected and we haven't read config yet, read it now
      if (previous?.connectedDeviceId == null && next.connectedDeviceId != null) {
        debugPrint('🔧 [ConfigWidget] Device just connected, reading configuration...');
        Future.delayed(const Duration(milliseconds: 500), () {
          _readDeviceConfiguration();
        });
      }
    });

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: AppEdgeInsets.md,
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.tune,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Device Configuration Controls',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Adjustable Settings',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                // Refresh button to re-read configuration from device
                IconButton(
                  onPressed: (!widget.hasConnectedDevice || isOperating) 
                      ? null 
                      : _readDeviceConfiguration,
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: 'Read current configuration from device',
                  style: IconButton.styleFrom(
                    minimumSize: const Size(32, 32),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Configure device parameters with proper data formatting and validation. Values shown are defaults - use refresh button to read actual device settings.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),

            // Device Name Configuration
            _buildConfigSection(
              context: context,
              title: 'Device Name',
              description: 'Change device display name (must start with "Forma#", max 32 chars)',
              uuid: BleConstants.nameChangeUuid,
              content: DeviceNameConfigWidget(
                hasConnectedDevice: widget.hasConnectedDevice,
                isOperating: isOperating,
              ),
            ),
            const SizedBox(height: 16),

            // Sleep Time Configuration  
            _buildConfigSection(
              context: context,
              title: 'Sleep Time',
              description: 'Inactivity timeout before device enters deep sleep (1-30 minutes)',
              uuid: BleConstants.sleepTimeUuid,
              content: SleepTimeConfigWidget(
                key: _sleepTimeKey,
                hasConnectedDevice: widget.hasConnectedDevice,
                isOperating: isOperating,
              ),
            ),
            const SizedBox(height: 16),

            // Gesture Configuration
            _buildConfigSection(
              context: context,
              title: 'Gesture Configuration',
              description: 'Configure flip gesture detection parameters',
              uuid: BleConstants.gestureConfigUuid,
              content: GestureConfigWidget(
                key: _gestureConfigKey,
                hasConnectedDevice: widget.hasConnectedDevice,
                isOperating: isOperating,
              ),
            ),
            const SizedBox(height: 16),

            // Hall Sensor Configuration
            _buildConfigSection(
              context: context,
              title: 'Hall Sensor Configuration',
              description: 'Configure magnetic field detection parameters',
              uuid: BleConstants.hallSensorConfigUuid,
              content: HallSensorConfigWidget(
                key: _hallSensorConfigKey,
                hasConnectedDevice: widget.hasConnectedDevice,
                isOperating: isOperating,
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfigSection({
    required BuildContext context,
    required String title,
    required String description,
    required String uuid,
    required Widget content,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: AppEdgeInsets.sm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            // UUID display
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.api,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'UUID: ',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  Expanded(
                    child: Text(
                      uuid,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  /// Read device configuration from BLE characteristics
  void _readDeviceConfiguration() {
    final testingState = ref.read(bleTestingControllerProvider);
    
    if (!widget.hasConnectedDevice || testingState.connectedDeviceId == null) {
      debugPrint('🔧 [ConfigWidget] Cannot read config - no device connected');
      return;
    }
    
    if (testingState.isLoading) {
      debugPrint('🔧 [ConfigWidget] Testing controller is still loading, retrying in 1 second...');
      Future.delayed(const Duration(seconds: 1), () {
        _readDeviceConfiguration();
      });
      return;
    }
    
    debugPrint('🔧 [ConfigWidget] Reading device configuration...');
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    // Read all configuration characteristics
    controller.readCharacteristic(BleConstants.sleepTimeUuid, 'Sleep Time');
    controller.readCharacteristic(BleConstants.gestureConfigUuid, 'Gesture Configuration');
    controller.readCharacteristic(BleConstants.hallSensorConfigUuid, 'Hall Sensor Configuration');
    debugPrint('🔧 [ConfigWidget] Initiated reads for all configuration characteristics');
  }

  /// Update UI values when device configuration is read
  void _updateValuesFromDevice(BleTestingState testingState) {
    debugPrint('🔧 [ConfigWidget] Updating values from device...');
    debugPrint('🔧 [ConfigWidget] Available characteristics: ${testingState.characteristicValues.keys.toList()}');
    
    // Update sleep time
    final sleepTimeValue = testingState.characteristicValues[BleConstants.sleepTimeUuid];
    if (sleepTimeValue != null && sleepTimeValue.isNotEmpty && sleepTimeValue != 'Empty') {
      final minutes = BleConfigParserService.parseSleepTimeString(sleepTimeValue);
      if (minutes != null) {
        (_sleepTimeKey.currentState as dynamic)?.updateSleepTime(minutes);
      }
    }

    // Update gesture configuration
    final gestureConfigValue = testingState.characteristicValues[BleConstants.gestureConfigUuid];
    if (gestureConfigValue != null && gestureConfigValue.isNotEmpty && gestureConfigValue != 'Empty') {
      final config = BleConfigParserService.parseGestureConfigString(gestureConfigValue);
      if (config != null) {
        (_gestureConfigKey.currentState as dynamic)?.updateFromConfig(config);
      }
    }

    // Update hall sensor configuration
    final hallConfigValue = testingState.characteristicValues[BleConstants.hallSensorConfigUuid];
    if (hallConfigValue != null && hallConfigValue.isNotEmpty && hallConfigValue != 'Empty') {
      final config = BleConfigParserService.parseHallSensorString(hallConfigValue);
      if (config != null) {
        (_hallSensorConfigKey.currentState as dynamic)?.updateFromConfig(config);
      }
    }
  }
}