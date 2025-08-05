import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';

/// Hall sensor configuration section widget
/// Extracted from device_basic_settings_card.dart to comply with file size limits
class HallSensorSettingsSection extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;
  final VoidCallback? onConfigChanged;

  const HallSensorSettingsSection({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
    this.onConfigChanged,
  });

  @override
  ConsumerState<HallSensorSettingsSection> createState() =>
      _HallSensorSettingsSectionState();
}

class _HallSensorSettingsSectionState
    extends ConsumerState<HallSensorSettingsSection> {
  bool _hallSensorEnabled = true;
  double _hallThresholdLeft = 1.8;
  double _hallThresholdRight = 1.8;
  double _hallDebounceTime = 50.0;
  final _leftThresholdController = TextEditingController();
  final _rightThresholdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _leftThresholdController.text = _hallThresholdLeft.toStringAsFixed(3);
    _rightThresholdController.text = _hallThresholdRight.toStringAsFixed(3);
  }

  @override
  void dispose() {
    _leftThresholdController.dispose();
    _rightThresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hall sensor header with toggle
        Row(
          children: [
            Icon(
              Icons.sensors,
              color: Theme.of(context).colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Expanded(
              child: Text(
                'Hall Sensor Detection',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                           ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            ),
            Switch(
              value: _hallSensorEnabled,
              onChanged: widget.hasConnectedDevice && !widget.isOperating
                  ? (value) => setState(() => _hallSensorEnabled = value)
                  : null,
            ),
          ],
        ),
        
        if (_hallSensorEnabled) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          
          Text(
            'Configure magnetic sensor thresholds for precise detection.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
          
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Left and right thresholds
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _leftThresholdController,
                  enabled: widget.hasConnectedDevice && !widget.isOperating,
                  decoration: const InputDecoration(
                    labelText: 'Left Threshold',
                    suffixText: 'V',
                    hintText: '1.800',
                    border: OutlineInputBorder(),
                    helperText: 'Range: 0.1V - 3.9V',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: _validateLeftThreshold,
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(
                child: TextField(
                  controller: _rightThresholdController,
                  enabled: widget.hasConnectedDevice && !widget.isOperating,
                  decoration: const InputDecoration(
                    labelText: 'Right Threshold',
                    suffixText: 'V',
                    hintText: '1.800',
                    border: OutlineInputBorder(),
                    helperText: 'Range: 0.1V - 3.9V',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: _validateRightThreshold,
                ),
              ),
            ],
          ),
          
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Debounce time slider
          Text(
            'Debounce Time: ${_hallDebounceTime.round()} ms',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
          Slider(
            value: _hallDebounceTime,
            min: 10.0,
            max: 200.0,
            divisions: 19,
            onChanged: widget.hasConnectedDevice && !widget.isOperating
                ? (value) => setState(() => _hallDebounceTime = value)
                : null,
          ),
          
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          
          // Apply button
          SizedBox(
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, 12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: (widget.hasConnectedDevice && !widget.isOperating)
                      ? () => _applyHallSensorConfig()
                      : null,
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, 12),
                  ),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: ResponsiveUtils.responsiveSpacing(context, 14),
                    ),
                    decoration: BoxDecoration(
                      color: (widget.hasConnectedDevice && !widget.isOperating)
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        ResponsiveUtils.responsiveBorderRadius(context, 12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: (widget.hasConnectedDevice && !widget.isOperating)
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
                          size: ResponsiveUtils.responsiveIconSize(context, 20),
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                        Text(
                          'Apply Hall Sensor Config',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                     ResponsiveUtils.responsiveFontScale(context),
                            color: (widget.hasConnectedDevice && !widget.isOperating)
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _validateLeftThreshold(String value) {
    final threshold = double.tryParse(value);
    if (threshold != null && threshold >= 0.1 && threshold <= 3.9) {
      setState(() => _hallThresholdLeft = threshold);
    }
  }

  void _validateRightThreshold(String value) {
    final threshold = double.tryParse(value);
    if (threshold != null && threshold >= 0.1 && threshold <= 3.9) {
      setState(() => _hallThresholdRight = threshold);
    }
  }

  void _applyHallSensorConfig() async {
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    try {
      // Pack hall sensor configuration into bytes (16 bytes total)
      // Format per BLE docs:
      // Bytes 0-3: float threshold_voltage_left (volts, little-endian)
      // Bytes 4-7: float threshold_voltage_right (volts, little-endian)  
      // Bytes 8-9: uint16_t debounce_time (ms, little-endian)
      // Byte 10: uint8_t enabled (0=disabled, 1=enabled)
      // Byte 11: uint8_t trigger_direction (0=voltage>threshold, 1=voltage<threshold)
      // Bytes 12-15: uint8_t reserved[4]
      final buffer = ByteData(16);
      buffer.setFloat32(0, _hallThresholdLeft, Endian.little);
      buffer.setFloat32(4, _hallThresholdRight, Endian.little);
      buffer.setUint16(8, _hallDebounceTime.round(), Endian.little);
      buffer.setUint8(10, _hallSensorEnabled ? 1 : 0);
      buffer.setUint8(11, 0); // trigger_direction: 0 = voltage > threshold
      // Set reserved bytes to 0
      for (int i = 12; i < 16; i++) {
        buffer.setUint8(i, 0);
      }
      
      final configBytes = buffer.buffer.asUint8List();
      
      // Write hall sensor configuration to BLE characteristic
      await controller.writeCharacteristicBytes(
        BleConstants.hallSensorConfigUuid,
        'Hall Sensor Config',
        configBytes,
      );
      
      _showSuccessMessage('Hall sensor configuration applied successfully');
      widget.onConfigChanged?.call();
    } catch (e) {
      _showErrorMessage('Failed to apply hall sensor configuration: $e');
    }
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.errorContainer,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Update values from BLE device configuration
  void updateFromDeviceConfig(Map<String, dynamic> config) {
    setState(() {
      _hallSensorEnabled = config['enabled'] ?? _hallSensorEnabled;
      _hallThresholdLeft = config['left'] ?? _hallThresholdLeft;
      _hallThresholdRight = config['right'] ?? _hallThresholdRight;
      _hallDebounceTime = config['debounce'] ?? _hallDebounceTime;
      
      // Update text controllers
      _leftThresholdController.text = _hallThresholdLeft.toStringAsFixed(3);
      _rightThresholdController.text = _hallThresholdRight.toStringAsFixed(3);
    });
  }
}