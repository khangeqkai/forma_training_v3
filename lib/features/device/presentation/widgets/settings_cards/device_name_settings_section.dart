import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/services/snackbar_service.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../domain/entities/ble_device_entity.dart';

/// Device name configuration section widget
/// Extracted from device_basic_settings_card.dart to comply with file size limits
class DeviceNameSettingsSection extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;
  final List<BleDeviceEntity> connectedDevices;
  final VoidCallback? onDeviceNameChanged;

  const DeviceNameSettingsSection({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
    required this.connectedDevices,
    this.onDeviceNameChanged,
  });

  @override
  ConsumerState<DeviceNameSettingsSection> createState() =>
      _DeviceNameSettingsSectionState();
}

class _DeviceNameSettingsSectionState
    extends ConsumerState<DeviceNameSettingsSection> {
  final _deviceNameController = TextEditingController();
  bool _isEditingName = false;
  static const String _requiredPrefix = 'Forma#';

  @override
  void initState() {
    super.initState();
    _updateDeviceInfo();
  }

  @override
  void didUpdateWidget(DeviceNameSettingsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasConnectedDevice != oldWidget.hasConnectedDevice ||
        widget.connectedDevices != oldWidget.connectedDevices) {
      _updateDeviceInfo();
    }
  }

  void _updateDeviceInfo() {
    if (widget.hasConnectedDevice && widget.connectedDevices.isNotEmpty) {
      final device = widget.connectedDevices.first;
      _deviceNameController.text = device.name;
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
        Text(
          'Device Name',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _deviceNameController,
                enabled: widget.hasConnectedDevice && !widget.isOperating && _isEditingName,
                inputFormatters: _isEditingName ? [_FormaNameInputFormatter()] : null,
                decoration: InputDecoration(
                  hintText: 'Enter device name (must start with $_requiredPrefix)',
                  border: _isEditingName ? const OutlineInputBorder() : InputBorder.none,
                  contentPadding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  filled: !_isEditingName,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  helperText: _isEditingName ? 'Cannot delete "$_requiredPrefix"' : null,
                  helperStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! * 
                             ResponsiveUtils.responsiveFontScale(context),
                  ),
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                           ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            if (_isEditingName) ...[ 
              IconButton(
                onPressed: widget.hasConnectedDevice && !widget.isOperating 
                    ? _saveDeviceName 
                    : null,
                icon: const Icon(Icons.check),
                tooltip: 'Save',
              ),
              IconButton(
                onPressed: _cancelNameEdit,
                icon: const Icon(Icons.close),
                tooltip: 'Cancel',
              ),
            ] else
              IconButton(
                onPressed: widget.hasConnectedDevice && !widget.isOperating 
                    ? _startNameEdit
                    : null,
                icon: const Icon(Icons.edit),
                tooltip: 'Edit name',
              ),
          ],
        ),
      ],
    );
  }

  void _saveDeviceName() async {
    final controller = ref.read(bleTestingControllerProvider.notifier);
    final newName = _deviceNameController.text.trim();
    
    if (newName.isEmpty) {
      _showErrorMessage('Device name cannot be empty');
      return;
    }
    
    if (!newName.startsWith(_requiredPrefix)) {
      _showErrorMessage('Device name must start with "$_requiredPrefix"');
      return;
    }
    
    try {
      // Write device name to BLE characteristic
      await controller.writeCharacteristic(
        BleConstants.nameChangeUuid,
        'Device Name',
        newName,
      );
      
      setState(() => _isEditingName = false);
      widget.onDeviceNameChanged?.call();
      
      _showSuccessMessage('Device name updated successfully');
    } catch (e) {
      _showErrorMessage('Failed to update device name: $e');
      // Reset to original name on error
      _updateDeviceInfo();
    }
  }

  void _startNameEdit() {
    setState(() {
      _isEditingName = true;
      // Ensure the name starts with the required prefix
      if (!_deviceNameController.text.startsWith(_requiredPrefix)) {
        _deviceNameController.text = _requiredPrefix + _deviceNameController.text;
      }
      // Position cursor at the end
      _deviceNameController.selection = TextSelection.collapsed(
        offset: _deviceNameController.text.length,
      );
    });
  }

  void _cancelNameEdit() {
    setState(() {
      _isEditingName = false;
      _updateDeviceInfo(); // Reset to original name
    });
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      SnackBarService.showSuccess(
        context,
        message,
      );
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      SnackBarService.showError(
        context,
        message,
      );
    }
  }
}

/// Custom input formatter to prevent deletion of "Forma#" prefix
class _FormaNameInputFormatter extends TextInputFormatter {
  static const String _requiredPrefix = 'Forma#';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // If the new value doesn't start with the required prefix, reject the change
    if (!newValue.text.startsWith(_requiredPrefix)) {
      // Keep the old value if it was valid, otherwise ensure prefix exists
      if (oldValue.text.startsWith(_requiredPrefix)) {
        return oldValue;
      } else {
        // Force the prefix if somehow it got lost
        return TextEditingValue(
          text: _requiredPrefix + newValue.text,
          selection: const TextSelection.collapsed(offset: _requiredPrefix.length),
        );
      }
    }

    // If trying to position cursor before the end of the prefix, move it after
    if (newValue.selection.baseOffset < _requiredPrefix.length) {
      return TextEditingValue(
        text: newValue.text,
        selection: const TextSelection.collapsed(offset: _requiredPrefix.length),
      );
    }

    return newValue;
  }
}