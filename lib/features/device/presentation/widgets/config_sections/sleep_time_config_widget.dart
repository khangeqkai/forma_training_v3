import 'dart:typed_data';
import '../../../../../core/services/snackbar_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../device_strings.dart';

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
          DeviceStrings.sleepTime(_sleepTimeMinutes.round()),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Slider(
          value: _sleepTimeMinutes,
          min: 3.0,
          max: 30.0,
          divisions: 27,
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
              child: FilledButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _writeSleepTime(context),
                icon: const Icon(Icons.schedule, size: AppIconSizes.sm),
                label: const Text(DeviceStrings.setSleepTime),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetSleepTimeToDefault(),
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

  void _writeSleepTime(BuildContext context) {
    final sleepTimeBytes = Uint8List(1);
    sleepTimeBytes[0] = _sleepTimeMinutes.round();
    
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristicBytes(
          BleConstants.sleepTimeUuid,
          'Sleep Time',
          sleepTimeBytes,
        )
        .catchError((Object error) {
          if (mounted) {
            SnackBarService.showError(
                this.context, DeviceStrings.writeFailed('Sleep Time', error));
          }
        });
  }

  void _resetSleepTimeToDefault() {
    setState(() {
      _sleepTimeMinutes = 3.0;
    });
  }
}