import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';

class GestureConfigWidget extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;

  const GestureConfigWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
  });

  @override
  ConsumerState<GestureConfigWidget> createState() =>
      _GestureConfigWidgetState();
}

class _GestureConfigWidgetState extends ConsumerState<GestureConfigWidget> {
  double _gestureThresholdHigh = 1800000.0;
  double _gestureThresholdLow = 1500000.0;
  double _gestureMinDuration = 25.0;
  double _gestureDebounceTime = 250.0;
  double _gestureTimeout = 500.0;
  bool _gestureEnabled = true;

  void updateFromConfig(Map<String, dynamic> config) {
    setState(() {
      _gestureThresholdHigh = config['threshold_high']!;
      _gestureThresholdLow = config['threshold_low']!;
      _gestureMinDuration = config['min_duration']!;
      _gestureDebounceTime = config['debounce_time']!;
      _gestureTimeout = config['timeout']!;
      _gestureEnabled = config['enabled']!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gesture enabled toggle
        SwitchListTile(
          title: const Text('Gesture Detection Enabled'),
          value: _gestureEnabled,
          onChanged: (!widget.hasConnectedDevice || widget.isOperating)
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
            setState(() {
              _gestureTimeout = value;
            });
          },
        ),
        
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ElevatedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _writeGestureConfig(context),
                icon: const Icon(Icons.gesture, size: 16),
                label: const Text('Update Config'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetGestureConfigToDefault(),
                icon: const Icon(Icons.restore, size: 16),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _writeGestureConfig(BuildContext context) {
    final data = ByteData(16);
    
    data.setFloat32(0, _gestureThresholdHigh, Endian.little);
    data.setFloat32(4, _gestureThresholdLow, Endian.little);
    data.setUint16(8, _gestureMinDuration.round(), Endian.little);
    data.setUint16(10, _gestureDebounceTime.round(), Endian.little);
    data.setUint16(12, _gestureTimeout.round(), Endian.little);
    data.setUint8(14, _gestureEnabled ? 1 : 0);
    data.setUint8(15, 0);
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.gestureConfigUuid,
          'Gesture Configuration',
          data.buffer.asUint8List(),
        );
  }

  void _resetGestureConfigToDefault() {
    setState(() {
      _gestureThresholdHigh = 1800000.0;
      _gestureThresholdLow = 1500000.0;
      _gestureMinDuration = 25.0;
      _gestureDebounceTime = 250.0;
      _gestureTimeout = 500.0;
      _gestureEnabled = true;
    });
  }
}