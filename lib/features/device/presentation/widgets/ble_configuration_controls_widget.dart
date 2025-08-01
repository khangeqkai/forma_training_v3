import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ble_constants.dart';
import '../controllers/ble_testing_controller.dart';

/// Widget for adjustable BLE device configuration settings
/// Provides specialized controls for device name, sleep time, gesture config, and hall sensor config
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
  // Device name state
  final _deviceNameController = TextEditingController();
  String _deviceNameError = '';

  // Sleep time state
  double _sleepTimeMinutes = 3.0;

  // Gesture configuration state
  double _gestureThresholdHigh = 1800000.0;
  double _gestureThresholdLow = 1500000.0;
  double _gestureMinDuration = 25.0;
  double _gestureDebounceTime = 250.0;
  double _gestureTimeout = 500.0;
  bool _gestureEnabled = true;

  // Hall sensor configuration state
  double _hallThresholdLeft = 2.05;
  double _hallThresholdRight = 2.05;
  double _hallDebounceTime = 50.0;
  bool _hallEnabled = true;
  bool _hallTriggerDirection = false; // false = voltage>threshold, true = voltage<threshold
  
  // Text controllers for hall sensor voltage inputs
  final _hallThresholdLeftController = TextEditingController();
  final _hallThresholdRightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize text controllers with default values
    _hallThresholdLeftController.text = _hallThresholdLeft.toStringAsFixed(3);
    _hallThresholdRightController.text = _hallThresholdRight.toStringAsFixed(3);
  }

  @override
  void dispose() {
    _deviceNameController.dispose();
    _hallThresholdLeftController.dispose();
    _hallThresholdRightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final isOperating = testingState.writingStates.values.any((writing) => writing);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Configure device parameters with proper data formatting and validation',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),

            // Device Name Configuration
            _buildDeviceNameSection(context, isOperating),
            const SizedBox(height: 16),

            // Sleep Time Configuration  
            _buildSleepTimeSection(context, isOperating),
            const SizedBox(height: 16),

            // Gesture Configuration
            _buildGestureConfigSection(context, isOperating),
            const SizedBox(height: 16),

            // Hall Sensor Configuration
            _buildHallSensorConfigSection(context, isOperating),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceNameSection(BuildContext context, bool isOperating) {
    return _buildConfigSection(
      context: context,
      title: 'Device Name',
      description: 'Change device display name (must start with "Forma#", max 32 chars)',
      uuid: BleConstants.nameChangeUuid,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _deviceNameController,
            enabled: widget.hasConnectedDevice && !isOperating,
            decoration: InputDecoration(
              labelText: 'Device Name',
              hintText: 'Forma#MyDevice',
              errorText: _deviceNameError.isEmpty ? null : _deviceNameError,
              border: const OutlineInputBorder(),
              prefixText: 'Forma#',
            ),
            maxLength: 32,
            onChanged: _validateDeviceName,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: (!widget.hasConnectedDevice || isOperating || _deviceNameError.isNotEmpty)
                ? null
                : () => _writeDeviceName(context),
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Update Name'),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTimeSection(BuildContext context, bool isOperating) {
    return _buildConfigSection(
      context: context,
      title: 'Sleep Time',
      description: 'Inactivity timeout before device enters deep sleep (1-30 minutes)',
      uuid: BleConstants.sleepTimeUuid,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sleep Time: ${_sleepTimeMinutes.round()} minutes',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Slider(
            value: _sleepTimeMinutes,
            min: 1.0,
            max: 30.0,
            divisions: 29,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _sleepTimeMinutes = value;
              });
            },
          ),
          ElevatedButton.icon(
            onPressed: (!widget.hasConnectedDevice || isOperating)
                ? null
                : () => _writeSleepTime(context),
            icon: const Icon(Icons.schedule, size: 16),
            label: const Text('Set Sleep Time'),
          ),
        ],
      ),
    );
  }

  Widget _buildGestureConfigSection(BuildContext context, bool isOperating) {
    return _buildConfigSection(
      context: context,
      title: 'Gesture Configuration',
      description: 'Configure flip gesture detection parameters',
      uuid: BleConstants.gestureConfigUuid,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gesture enabled toggle
          SwitchListTile(
            title: const Text('Gesture Detection Enabled'),
            value: _gestureEnabled,
            onChanged: (!widget.hasConnectedDevice || isOperating)
                ? null
                : (value) {
                    setState(() {
                      _gestureEnabled = value;
                    });
                  },
          ),
          const SizedBox(height: 8),
          
          // Threshold High
          Text('High Threshold: ${(_gestureThresholdHigh / 1000000).toStringAsFixed(1)}M deg/sec'),
          Slider(
            value: _gestureThresholdHigh,
            min: 1500000.0,
            max: 3000000.0,
            divisions: 30,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _gestureThresholdHigh = value;
              });
            },
          ),
          
          // Threshold Low
          Text('Low Threshold: ${(_gestureThresholdLow / 1000000).toStringAsFixed(1)}M deg/sec'),
          Slider(
            value: _gestureThresholdLow,
            min: 1000000.0,
            max: 2500000.0,
            divisions: 30,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _gestureThresholdLow = value;
              });
            },
          ),
          
          // Min Duration
          Text('Min Duration: ${_gestureMinDuration.round()} ms'),
          Slider(
            value: _gestureMinDuration,
            min: 10.0,
            max: 200.0,
            divisions: 19,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _gestureMinDuration = value;
              });
            },
          ),
          
          // Debounce Time
          Text('Debounce Time: ${_gestureDebounceTime.round()} ms'),
          Slider(
            value: _gestureDebounceTime,
            min: 100.0,
            max: 1000.0,
            divisions: 18,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _gestureDebounceTime = value;
              });
            },
          ),
          
          // Timeout
          Text('Timeout: ${_gestureTimeout.round()} ms'),
          Slider(
            value: _gestureTimeout,
            min: 200.0,
            max: 2000.0,
            divisions: 18,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _gestureTimeout = value;
              });
            },
          ),
          
          ElevatedButton.icon(
            onPressed: (!widget.hasConnectedDevice || isOperating)
                ? null
                : () => _writeGestureConfig(context),
            icon: const Icon(Icons.gesture, size: 16),
            label: const Text('Update Gesture Config'),
          ),
        ],
      ),
    );
  }

  Widget _buildHallSensorConfigSection(BuildContext context, bool isOperating) {
    return _buildConfigSection(
      context: context,
      title: 'Hall Sensor Configuration',
      description: 'Configure magnetic field detection parameters',
      uuid: BleConstants.hallSensorConfigUuid,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hall sensor enabled toggle
          SwitchListTile(
            title: const Text('Hall Sensor Detection Enabled'),
            value: _hallEnabled,
            onChanged: (!widget.hasConnectedDevice || isOperating)
                ? null
                : (value) {
                    setState(() {
                      _hallEnabled = value;
                    });
                  },
          ),
          const SizedBox(height: 8),
          
          // Left threshold
          const Text('Left Threshold (0.1V - 3.9V, step: 0.005V)'),
          const SizedBox(height: 4),
          TextField(
            controller: _hallThresholdLeftController,
            enabled: widget.hasConnectedDevice && !isOperating,
            decoration: const InputDecoration(
              labelText: 'Left Threshold (V)',
              hintText: '2.050',
              suffixText: 'V',
              border: OutlineInputBorder(),
              helperText: 'Range: 0.1V - 3.9V (0.005V resolution)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) => _validateHallThreshold(value, true),
          ),
          const SizedBox(height: 8),
          
          // Right threshold
          const Text('Right Threshold (0.1V - 3.9V, step: 0.005V)'),
          const SizedBox(height: 4),
          TextField(
            controller: _hallThresholdRightController,
            enabled: widget.hasConnectedDevice && !isOperating,
            decoration: const InputDecoration(
              labelText: 'Right Threshold (V)',
              hintText: '2.050',
              suffixText: 'V',
              border: OutlineInputBorder(),
              helperText: 'Range: 0.1V - 3.9V (0.005V resolution)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) => _validateHallThreshold(value, false),
          ),
          const SizedBox(height: 8),
          
          // Debounce time
          Text('Debounce Time: ${_hallDebounceTime.round()} ms'),
          Slider(
            value: _hallDebounceTime,
            min: 10.0,
            max: 1000.0,
            divisions: 99,
            onChanged: (!widget.hasConnectedDevice || isOperating) ? null : (value) {
              setState(() {
                _hallDebounceTime = value;
              });
            },
          ),
          
          // Trigger direction
          SwitchListTile(
            title: const Text('Trigger Direction'),
            subtitle: Text(_hallTriggerDirection 
                ? 'Trigger when voltage < threshold'
                : 'Trigger when voltage > threshold'),
            value: _hallTriggerDirection,
            onChanged: (!widget.hasConnectedDevice || isOperating)
                ? null
                : (value) {
                    setState(() {
                      _hallTriggerDirection = value;
                    });
                  },
          ),
          
          ElevatedButton.icon(
            onPressed: (!widget.hasConnectedDevice || isOperating)
                ? null
                : () => _writeHallSensorConfig(context),
            icon: const Icon(Icons.sensors, size: 16),
            label: const Text('Update Hall Sensor Config'),
          ),
        ],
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
        padding: const EdgeInsets.all(12.0),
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

  void _validateDeviceName(String value) {
    setState(() {
      if (value.isEmpty) {
        _deviceNameError = 'Device name cannot be empty';
      } else if ('Forma#$value'.length > 32) {
        _deviceNameError = 'Device name must be 32 characters or less (including Forma# prefix)';
      } else {
        _deviceNameError = '';
      }
    });
  }

  void _validateHallThreshold(String value, bool isLeft) {
    if (value.isEmpty) return;
    
    final parsedValue = double.tryParse(value);
    if (parsedValue == null) return;
    
    // Validate range (0.1V - 3.9V)
    if (parsedValue < 0.1 || parsedValue > 3.9) return;
    
    // Round to nearest 0.005V increment
    final roundedValue = (parsedValue / 0.005).round() * 0.005;
    
    setState(() {
      if (isLeft) {
        _hallThresholdLeft = roundedValue;
      } else {
        _hallThresholdRight = roundedValue;
      }
    });
    
    // Update the text field with rounded value if different
    if ((roundedValue - parsedValue).abs() > 0.001) {
      final controller = isLeft ? _hallThresholdLeftController : _hallThresholdRightController;
      controller.text = roundedValue.toStringAsFixed(3);
      // Move cursor to end
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );
    }
  }

  void _writeDeviceName(BuildContext context) {
    // The text field already shows "Forma#" as prefixText, so we need to add it to the actual value
    final name = 'Forma#${_deviceNameController.text}';
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristic(
          BleConstants.nameChangeUuid,
          'Device Name',
          name,
        );
  }

  void _writeSleepTime(BuildContext context) {
    final sleepTimeBytes = Uint8List(1);
    sleepTimeBytes[0] = _sleepTimeMinutes.round();
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.sleepTimeUuid,
          'Sleep Time',
          sleepTimeBytes,
        );
  }

  void _writeGestureConfig(BuildContext context) {
    final data = ByteData(16);
    
    // Bytes 0-3: float threshold_high (little-endian)
    data.setFloat32(0, _gestureThresholdHigh, Endian.little);
    
    // Bytes 4-7: float threshold_low (little-endian)
    data.setFloat32(4, _gestureThresholdLow, Endian.little);
    
    // Bytes 8-9: uint16_t min_duration (little-endian)
    data.setUint16(8, _gestureMinDuration.round(), Endian.little);
    
    // Bytes 10-11: uint16_t debounce_time (little-endian)
    data.setUint16(10, _gestureDebounceTime.round(), Endian.little);
    
    // Bytes 12-13: uint16_t timeout (little-endian)
    data.setUint16(12, _gestureTimeout.round(), Endian.little);
    
    // Byte 14: uint8_t enabled
    data.setUint8(14, _gestureEnabled ? 1 : 0);
    
    // Byte 15: uint8_t reserved
    data.setUint8(15, 0);
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.gestureConfigUuid,
          'Gesture Configuration',
          data.buffer.asUint8List(),
        );
  }

  void _writeHallSensorConfig(BuildContext context) {
    final data = ByteData(16);
    
    // Bytes 0-3: float threshold_voltage_left (little-endian)
    data.setFloat32(0, _hallThresholdLeft, Endian.little);
    
    // Bytes 4-7: float threshold_voltage_right (little-endian)
    data.setFloat32(4, _hallThresholdRight, Endian.little);
    
    // Bytes 8-9: uint16_t debounce_time (little-endian)
    data.setUint16(8, _hallDebounceTime.round(), Endian.little);
    
    // Byte 10: uint8_t enabled
    data.setUint8(10, _hallEnabled ? 1 : 0);
    
    // Byte 11: uint8_t trigger_direction
    data.setUint8(11, _hallTriggerDirection ? 1 : 0);
    
    // Bytes 12-15: uint8_t reserved[4]
    for (int i = 12; i < 16; i++) {
      data.setUint8(i, 0);
    }
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.hallSensorConfigUuid,
          'Hall Sensor Configuration',
          data.buffer.asUint8List(),
        );
  }
}