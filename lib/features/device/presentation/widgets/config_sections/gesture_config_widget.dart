import 'dart:typed_data';
import '../../../../../core/services/snackbar_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../device_strings.dart';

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
          title: const Text(DeviceStrings.gestureDetectionEnabled),
          value: _gestureEnabled,
          onChanged: (!widget.hasConnectedDevice || widget.isOperating)
              ? null
              : (value) {
                  setState(() {
                    _gestureEnabled = value;
                  });
                },
        ),
        const SizedBox(height: AppSpacing.sm),
        
        // Threshold High
        Text(DeviceStrings.highThreshold((_gestureThresholdHigh / 1000000).toStringAsFixed(1))),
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
        Text(DeviceStrings.lowThreshold((_gestureThresholdLow / 1000000).toStringAsFixed(1))),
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
        Text(DeviceStrings.minDuration(_gestureMinDuration.round())),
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
        Text(DeviceStrings.gestureDebounceTime(_gestureDebounceTime.round())),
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
        Text(DeviceStrings.timeout(_gestureTimeout.round())),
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
              child: FilledButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _writeGestureConfig(context),
                icon: const Icon(Icons.gesture, size: AppIconSizes.sm),
                label: const Text(DeviceStrings.updateConfig),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetGestureConfigToDefault(),
                icon: const Icon(Icons.restore, size: AppIconSizes.sm),
                label: const Text(DeviceStrings.reset),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.backgroundBottom,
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
        )
        .catchError((Object error) {
          if (mounted) {
            SnackBarService.showError(
                this.context, DeviceStrings.writeFailed('Gesture Configuration', error));
          }
        });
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