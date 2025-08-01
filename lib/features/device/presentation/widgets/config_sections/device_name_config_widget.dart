import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';

class DeviceNameConfigWidget extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;

  const DeviceNameConfigWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
  });

  @override
  ConsumerState<DeviceNameConfigWidget> createState() =>
      _DeviceNameConfigWidgetState();
}

class _DeviceNameConfigWidgetState extends ConsumerState<DeviceNameConfigWidget> {
  final _deviceNameController = TextEditingController();
  String _deviceNameError = '';

  @override
  void dispose() {
    _deviceNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _deviceNameController,
          enabled: widget.hasConnectedDevice && !widget.isOperating,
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
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ElevatedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating || _deviceNameError.isNotEmpty)
                    ? null
                    : () => _writeDeviceName(context),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Update Name'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetDeviceNameToDefault(),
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

  void _writeDeviceName(BuildContext context) {
    final name = 'Forma#${_deviceNameController.text}';
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristic(
          BleConstants.nameChangeUuid,
          'Device Name',
          name,
        );
  }

  void _resetDeviceNameToDefault() {
    setState(() {
      _deviceNameController.text = 'Due';
      _deviceNameError = '';
    });
  }
}