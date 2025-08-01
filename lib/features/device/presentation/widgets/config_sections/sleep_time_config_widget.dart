import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';

class SleepTimeConfigWidget extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;

  const SleepTimeConfigWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
  });

  @override
  ConsumerState<SleepTimeConfigWidget> createState() =>
      _SleepTimeConfigWidgetState();
}

class _SleepTimeConfigWidgetState extends ConsumerState<SleepTimeConfigWidget> {
  double _sleepTimeMinutes = 3.0;

  void updateSleepTime(double minutes) {
    setState(() {
      _sleepTimeMinutes = minutes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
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
          onChanged: (!widget.hasConnectedDevice || widget.isOperating) ? null : (value) {
            setState(() {
              _sleepTimeMinutes = value;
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
                    : () => _writeSleepTime(context),
                icon: const Icon(Icons.schedule, size: 16),
                label: const Text('Set Sleep Time'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetSleepTimeToDefault(),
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

  void _resetSleepTimeToDefault() {
    setState(() {
      _sleepTimeMinutes = 3.0;
    });
  }
}