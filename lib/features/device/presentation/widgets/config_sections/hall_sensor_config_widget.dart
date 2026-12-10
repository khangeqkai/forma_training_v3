import 'dart:typed_data';
import '../../../../../core/services/snackbar_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../device_strings.dart';

class HallSensorConfigWidget extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;

  const HallSensorConfigWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
  });

  @override
  ConsumerState<HallSensorConfigWidget> createState() =>
      _HallSensorConfigWidgetState();
}

class _HallSensorConfigWidgetState extends ConsumerState<HallSensorConfigWidget> {
  double _hallThresholdLeft = 1.8;
  double _hallThresholdRight = 1.8;
  double _hallDebounceTime = 50.0;
  bool _hallEnabled = true;
  bool _hallTriggerDirection = false;
  
  final _hallThresholdLeftController = TextEditingController();
  final _hallThresholdRightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hallThresholdLeftController.text = _hallThresholdLeft.toStringAsFixed(3);
    _hallThresholdRightController.text = _hallThresholdRight.toStringAsFixed(3);
  }

  @override
  void dispose() {
    _hallThresholdLeftController.dispose();
    _hallThresholdRightController.dispose();
    super.dispose();
  }

  void updateFromConfig(Map<String, dynamic> config) {
    setState(() {
      _hallThresholdLeft = config['left']!;
      _hallThresholdRight = config['right']!;
      _hallDebounceTime = config['debounce']!;
      _hallEnabled = config['enabled']!;
      _hallTriggerDirection = config['trigger_direction']!;
      
      _hallThresholdLeftController.text = _hallThresholdLeft.toStringAsFixed(3);
      _hallThresholdRightController.text = _hallThresholdRight.toStringAsFixed(3);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hall sensor enabled toggle
        SwitchListTile(
          title: const Text(DeviceStrings.hallSensorDetectionEnabled),
          value: _hallEnabled,
          onChanged: (!widget.hasConnectedDevice || widget.isOperating)
              ? null
              : (value) {
                  setState(() {
                    _hallEnabled = value;
                  });
                },
        ),
        const SizedBox(height: AppSpacing.sm),
        
        // Left threshold
        const Text(DeviceStrings.leftThresholdRange),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _hallThresholdLeftController,
          enabled: widget.hasConnectedDevice && !widget.isOperating,
          decoration: const InputDecoration(
            labelText: DeviceStrings.leftThresholdVolts,
            hintText: '2.050',
            suffixText: 'V',
            border: OutlineInputBorder(),
            helperText: DeviceStrings.thresholdRangeResolution,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => _validateHallThreshold(value, true),
        ),
        const SizedBox(height: AppSpacing.sm),
        
        // Right threshold
        const Text(DeviceStrings.rightThresholdRange),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _hallThresholdRightController,
          enabled: widget.hasConnectedDevice && !widget.isOperating,
          decoration: const InputDecoration(
            labelText: DeviceStrings.rightThresholdVolts,
            hintText: '2.050',
            suffixText: 'V',
            border: OutlineInputBorder(),
            helperText: DeviceStrings.thresholdRangeResolution,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => _validateHallThreshold(value, false),
        ),
        const SizedBox(height: AppSpacing.sm),
        
        // Debounce time
        Text(DeviceStrings.debounceTime(_hallDebounceTime.round())),
        Slider(
          value: _hallDebounceTime,
          min: 10.0,
          max: 1000.0,
          divisions: 99,
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
            setState(() {
              _hallDebounceTime = value;
            });
          },
        ),
        
        // Trigger direction
        SwitchListTile(
          title: const Text(DeviceStrings.triggerDirection),
          subtitle: Text(_hallTriggerDirection 
              ? 'Trigger when voltage < threshold'
              : 'Trigger when voltage > threshold'),
          value: _hallTriggerDirection,
          onChanged: (!widget.hasConnectedDevice || widget.isOperating)
              ? null
              : (value) {
                  setState(() {
                    _hallTriggerDirection = value;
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
                    : () => _writeHallSensorConfig(context),
                icon: const Icon(Icons.sensors, size: AppIconSizes.sm),
                label: const Text(DeviceStrings.updateConfig),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetHallSensorConfigToDefault(),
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

  void _validateHallThreshold(String value, bool isLeft) {
    if (value.isEmpty) return;
    
    final parsedValue = double.tryParse(value);
    if (parsedValue == null) return;
    
    if (parsedValue < 0.1 || parsedValue > 3.9) return;
    
    final roundedValue = (parsedValue / 0.005).round() * 0.005;
    
    setState(() {
      if (isLeft) {
        _hallThresholdLeft = roundedValue;
      } else {
        _hallThresholdRight = roundedValue;
      }
    });
    
    if ((roundedValue - parsedValue).abs() > 0.001) {
      final controller = isLeft ? _hallThresholdLeftController : _hallThresholdRightController;
      controller.text = roundedValue.toStringAsFixed(3);
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );
    }
  }

  void _writeHallSensorConfig(BuildContext context) {
    final data = ByteData(16);
    
    data.setFloat32(0, _hallThresholdLeft, Endian.little);
    data.setFloat32(4, _hallThresholdRight, Endian.little);
    data.setUint16(8, _hallDebounceTime.round(), Endian.little);
    data.setUint8(10, _hallEnabled ? 1 : 0);
    data.setUint8(11, _hallTriggerDirection ? 1 : 0);
    for (int i = 12; i < 16; i++) {
      data.setUint8(i, 0);
    }
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.hallSensorConfigUuid,
          'Hall Sensor Configuration',
          data.buffer.asUint8List(),
        )
        .catchError((Object error) {
          if (mounted) {
            SnackBarService.showError(
                this.context, DeviceStrings.writeFailed('Hall Sensor Configuration', error));
          }
        });
  }

  void _resetHallSensorConfigToDefault() {
    setState(() {
      _hallThresholdLeft = 1.8;
      _hallThresholdRight = 1.8;
      _hallDebounceTime = 50.0;
      _hallEnabled = true;
      _hallTriggerDirection = false;
      
      _hallThresholdLeftController.text = _hallThresholdLeft.toStringAsFixed(3);
      _hallThresholdRightController.text = _hallThresholdRight.toStringAsFixed(3);
    });
  }
}