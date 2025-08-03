import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/colors.dart';
import '../../../constants/gesture_profiles.dart';
import '../../../domain/entities/ble_device_entity.dart';

class DeviceBasicSettingsCard extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final List<BleDeviceEntity> connectedDevices;
  final bool isOperating;
  final VoidCallback? onDeviceNameChanged;
  const DeviceBasicSettingsCard({
    super.key,
    required this.hasConnectedDevice,
    required this.connectedDevices,
    required this.isOperating,
    this.onDeviceNameChanged,
  });

  @override
  ConsumerState<DeviceBasicSettingsCard> createState() =>
      _DeviceBasicSettingsCardState();
}

class _DeviceBasicSettingsCardState extends ConsumerState<DeviceBasicSettingsCard> {
  final _deviceNameController = TextEditingController();
  int _selectedSleepTimeout = SleepTimeouts.defaultTimeout;
  bool _isEditingName = false;
  
  // Hall sensor settings
  bool _hallSensorEnabled = true;
  double _hallThresholdLeft = 1.8;
  double _hallThresholdRight = 1.8;
  double _hallDebounceTime = 50.0;
  final _leftThresholdController = TextEditingController();
  final _rightThresholdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _updateDeviceInfo();
    _leftThresholdController.text = _hallThresholdLeft.toStringAsFixed(3);
    _rightThresholdController.text = _hallThresholdRight.toStringAsFixed(3);
  }

  @override
  void didUpdateWidget(DeviceBasicSettingsCard oldWidget) {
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
    _leftThresholdController.dispose();
    _rightThresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, 16),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 16),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 24),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Expanded(
                      child: Text(
                        'Device Settings',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * 
                                   ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                    ),
                    // Connection status
                    _buildConnectionStatus(context),
                  ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Device Name Section
                _buildDeviceNameSection(context),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Sleep Timeout Section
                _buildSleepTimeoutSection(context),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                // Hall Sensor Section
                _buildHallSensorSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionStatus(BuildContext context) {
    final isConnected = widget.hasConnectedDevice && widget.connectedDevices.isNotEmpty;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      ),
      decoration: BoxDecoration(
        color: isConnected
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, 12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
            size: ResponsiveUtils.responsiveIconSize(context, 16),
            color: isConnected
                ? Theme.of(context).colorScheme.onPrimaryContainer
                : Theme.of(context).colorScheme.onErrorContainer,
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            isConnected ? 'Connected' : 'No Device',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isConnected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onErrorContainer,
              fontSize: Theme.of(context).textTheme.labelSmall!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceNameSection(BuildContext context) {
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
                decoration: InputDecoration(
                  hintText: 'Enter device name',
                  border: _isEditingName ? const OutlineInputBorder() : InputBorder.none,
                  contentPadding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  filled: !_isEditingName,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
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
                    ? () => setState(() => _isEditingName = true)
                    : null,
                icon: const Icon(Icons.edit),
                tooltip: 'Edit name',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSleepTimeoutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sleep Timeout',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        DropdownButtonFormField<int>(
          value: _selectedSleepTimeout,
          onChanged: widget.hasConnectedDevice && !widget.isOperating 
              ? (value) => setState(() => _selectedSleepTimeout = value!)
              : null,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            contentPadding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
          ),
          items: SleepTimeouts.options.map((option) {
            return DropdownMenuItem<int>(
              value: option.value,
              child: Text(
                option.key,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                           ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }


  Widget _buildHallSensorSection(BuildContext context) {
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
                  decoration: InputDecoration(
                    labelText: 'Left Threshold',
                    suffixText: 'V',
                    hintText: '1.800',
                    border: const OutlineInputBorder(),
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
                  decoration: InputDecoration(
                    labelText: 'Right Threshold',
                    suffixText: 'V',
                    hintText: '1.800',
                    border: const OutlineInputBorder(),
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
          
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          
          // Apply hall sensor button
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.responsiveSpacing(context, 48),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, 12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, 12),
                  ),
                  onTap: widget.hasConnectedDevice && !widget.isOperating 
                      ? _applyHallSensorConfig 
                      : null,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sensors,
                          size: ResponsiveUtils.responsiveIconSize(context, 16),
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                        Text(
                          'Apply Hall Sensor Config',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                     ResponsiveUtils.responsiveFontScale(context),
                            color: Theme.of(context).colorScheme.onSurface,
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


  void _saveDeviceName() {
    // TODO: Implement device name saving via BLE
    setState(() => _isEditingName = false);
    widget.onDeviceNameChanged?.call();
  }

  void _cancelNameEdit() {
    setState(() {
      _isEditingName = false;
      _updateDeviceInfo(); // Reset to original name
    });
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

  void _applyHallSensorConfig() {
    // TODO: Implement hall sensor configuration via BLE
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hall sensor configuration applied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

}