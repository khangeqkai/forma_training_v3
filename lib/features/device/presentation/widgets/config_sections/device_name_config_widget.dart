import 'package:flutter/material.dart';
import '../../../../../core/services/snackbar_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../device_strings.dart';

/// Input formatter that enforces Forma# prefix and prevents deletion
class FormaDeviceNameFormatter extends TextInputFormatter {
  static const String prefix = 'Forma#';
  
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // If the new value doesn't start with the prefix, restore it
    if (!newValue.text.startsWith(prefix)) {
      // If user is trying to delete prefix, restore old value
      if (oldValue.text.startsWith(prefix)) {
        return oldValue;
      }
      // If no prefix at all, add it
      final newText = prefix + newValue.text;
      return TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
    
    // Ensure cursor can't be placed before the prefix
    if (newValue.selection.baseOffset < prefix.length) {
      return TextEditingValue(
        text: newValue.text,
        selection: const TextSelection.collapsed(offset: prefix.length),
      );
    }
    
    return newValue;
  }
}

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
  void initState() {
    super.initState();
    // Initialize with prefix if empty
    if (_deviceNameController.text.isEmpty) {
      _deviceNameController.text = FormaDeviceNameFormatter.prefix;
    }
  }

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
            labelText: DeviceStrings.deviceName,
            hintText: DeviceStrings.deviceNameHint,
            errorText: _deviceNameError.isEmpty ? null : _deviceNameError,
            border: const OutlineInputBorder(),
            helperText: DeviceStrings.deviceNameHelper,
          ),
          maxLength: 32,
          inputFormatters: [
            FormaDeviceNameFormatter(),
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9#]')),
          ],
          onChanged: _validateDeviceName,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating || _deviceNameError.isNotEmpty)
                    ? null
                    : () => _writeDeviceName(context),
                icon: const Icon(Icons.edit, size: AppIconSizes.sm),
                label: const Text(DeviceStrings.updateName),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: (!widget.hasConnectedDevice || widget.isOperating)
                    ? null
                    : () => _resetDeviceNameToDefault(),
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

  void _validateDeviceName(String value) {
    setState(() {
      const prefix = FormaDeviceNameFormatter.prefix;
      
      if (value.isEmpty || value == prefix) {
        _deviceNameError = 'Device name cannot be empty';
      } else if (!value.startsWith(prefix)) {
        _deviceNameError = 'Device name must start with Forma#';
      } else if (value.length <= prefix.length) {
        _deviceNameError = 'Must have at least 1 character after Forma#';
      } else if (value.length > 32) {
        _deviceNameError = 'Device name must be 32 characters or less';
      } else {
        // Extract the part after the prefix and validate
        final deviceNamePart = value.substring(prefix.length);
        if (deviceNamePart.trim().isEmpty) {
          _deviceNameError = 'Device name cannot be just spaces after Forma#';
        } else if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(deviceNamePart)) {
          _deviceNameError = 'Device name can only contain letters and numbers after Forma#';
        } else {
          _deviceNameError = '';
        }
      }
    });
  }

  void _writeDeviceName(BuildContext context) {
    final name = _deviceNameController.text; // Already contains Forma# prefix
    ref
        .read(bleTestingControllerProvider.notifier)
        .writeCharacteristic(
          BleConstants.nameChangeUuid,
          'Device Name',
          name,
        )
        .catchError((Object error) {
          if (mounted) {
            SnackBarService.showError(
                this.context, DeviceStrings.writeFailed('Device Name', error));
          }
        });
  }

  void _resetDeviceNameToDefault() {
    setState(() {
      _deviceNameController.text = 'Forma#Due';
      _deviceNameError = '';
    });
  }
}