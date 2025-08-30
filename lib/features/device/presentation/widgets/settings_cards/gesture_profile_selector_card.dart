import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'dart:typed_data';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../constants/gesture_profiles.dart';
import '../../../core/ble_constants.dart';
import '../../controllers/ble_testing_controller.dart';
import '../../../domain/services/ble_config_parser_service.dart';

class GestureProfileSelectorCard extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;
  final GestureProfile? currentProfile;
  final VoidCallback? onProfileChanged;

  const GestureProfileSelectorCard({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
    this.currentProfile,
    this.onProfileChanged,
  });

  @override
  ConsumerState<GestureProfileSelectorCard> createState() =>
      _GestureProfileSelectorCardState();
}

class _GestureProfileSelectorCardState extends ConsumerState<GestureProfileSelectorCard> {
  GestureProfile _selectedProfile = GestureProfiles.defaultProfile;
  bool _gestureEnabled = true;

  @override
  void initState() {
    super.initState();
    if (widget.currentProfile != null) {
      _selectedProfile = widget.currentProfile!;
    }
    
    // Schedule device config reading after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readDeviceConfiguration();
    });
  }

  @override
  void didUpdateWidget(GestureProfileSelectorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentProfile != null && widget.currentProfile != oldWidget.currentProfile) {
      setState(() {
        _selectedProfile = widget.currentProfile!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for BLE testing state changes to update UI with device values
    ref.listen(bleTestingControllerProvider, (previous, next) {
      _updateValuesFromDevice(next);
    });

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, 16),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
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
                // Header with gesture toggle
                _buildHeader(context),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Profile selector
                if (_gestureEnabled) ...[
                  _buildProfileDropdown(context),
                  
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Apply button
                  _buildApplyButton(context),
                ] else
                  _buildDisabledMessage(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.gesture,
          color: Theme.of(context).colorScheme.primary,
          size: ResponsiveUtils.responsiveIconSize(context, 24),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Expanded(
          child: Text(
            'Gesture Sensitivity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
        Switch(
          value: _gestureEnabled,
          onChanged: widget.hasConnectedDevice && !widget.isOperating
              ? (value) => setState(() => _gestureEnabled = value)
              : null,
        ),
      ],
    );
  }

  Widget _buildProfileDropdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sensitivity Level',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        DropdownButtonFormField<GestureProfile>(
          initialValue: _selectedProfile,
          onChanged: widget.hasConnectedDevice && !widget.isOperating
              ? (profile) => setState(() => _selectedProfile = profile!)
              : null,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            contentPadding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
          ),
          items: GestureProfiles.all.map((profile) {
            return DropdownMenuItem<GestureProfile>(
              value: profile,
              child: Text(
                profile.name,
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


  Widget _buildApplyButton(BuildContext context) {
    final canApply = widget.hasConnectedDevice && !widget.isOperating;
    
    return SizedBox(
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
            onTap: canApply ? _applyProfile : null,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.gesture,
                    size: ResponsiveUtils.responsiveIconSize(context, 16),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                  Text(
                    'Apply ${_selectedProfile.name} Profile',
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
    );
  }

  Widget _buildDisabledMessage(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, 12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: ResponsiveUtils.responsiveIconSize(context, 20),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              'Gesture detection is disabled. Enable it above to configure sensitivity.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                         ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyProfile() async {
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    try {
      // Pack gesture configuration into bytes (16 bytes total)
      final config = _selectedProfile.toConfigMap();
      
      // Format per BLE docs:
      // Bytes 0-3: float threshold_high (degrees/sec, little-endian)
      // Bytes 4-7: float threshold_low (degrees/sec, little-endian)
      // Bytes 8-9: uint16_t min_duration (ms, little-endian)
      // Bytes 10-11: uint16_t debounce_time (ms, little-endian)
      // Bytes 12-13: uint16_t timeout (ms, little-endian)
      // Byte 14: uint8_t enabled (0=disabled, 1=enabled)
      // Byte 15: uint8_t reserved
      final buffer = ByteData(16);
      buffer.setFloat32(0, config['threshold_high']?.toDouble() ?? BleConstants.gestureThresholdHigh, Endian.little);
      buffer.setFloat32(4, config['threshold_low']?.toDouble() ?? BleConstants.gestureThresholdLow, Endian.little);
      buffer.setUint16(8, (config['min_duration'] ?? BleConstants.gestureMinDuration).round(), Endian.little);
      buffer.setUint16(10, (config['debounce_time'] ?? BleConstants.gestureDebounceTime.inMilliseconds).round(), Endian.little);
      buffer.setUint16(12, (config['timeout'] ?? BleConstants.gesturePersistenceTimeout.inMilliseconds).round(), Endian.little);
      buffer.setUint8(14, _gestureEnabled ? 1 : 0);
      buffer.setUint8(15, 0); // reserved byte
      
      final configBytes = buffer.buffer.asUint8List();
      
      // Write gesture configuration to BLE characteristic
      await controller.writeCharacteristicBytes(
        BleConstants.gestureConfigUuid,
        'Gesture Config',
        configBytes,
      );
      
      // Call the callback after successful write
      widget.onProfileChanged?.call();
      
      _showSuccessMessage('Applied ${_selectedProfile.name} profile successfully');
    } catch (e) {
      _showErrorMessage('Failed to apply gesture profile: $e');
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

  /// Read device configuration from BLE characteristics
  void _readDeviceConfiguration() {
    if (!widget.hasConnectedDevice) {
      return;
    }

    final testingState = ref.read(bleTestingControllerProvider);
    
    if (testingState.connectedDeviceId == null || testingState.isLoading) {
      // Retry after a delay if not ready
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _readDeviceConfiguration();
      });
      return;
    }
    
    final controller = ref.read(bleTestingControllerProvider.notifier);
    
    // Read gesture configuration characteristic
    controller.readCharacteristic(BleConstants.gestureConfigUuid, 'Gesture Configuration');
  }

  /// Update UI values when device configuration is read
  void _updateValuesFromDevice(dynamic testingState) {
    // Update gesture configuration from device
    final gestureConfigValue = testingState.characteristicValues[BleConstants.gestureConfigUuid];
    if (gestureConfigValue != null && gestureConfigValue.isNotEmpty && gestureConfigValue != 'Empty') {
      final config = BleConfigParserService.parseGestureConfigString(gestureConfigValue);
      if (config != null) {
        setState(() {
          _gestureEnabled = config['enabled'] ?? _gestureEnabled;
          
          // Try to match the configuration to a known profile
          final matchedProfile = _findMatchingProfile(config);
          if (matchedProfile != null) {
            _selectedProfile = matchedProfile;
          }
        });
      }
    }
  }

  /// Find a gesture profile that matches the device configuration
  GestureProfile? _findMatchingProfile(Map<String, dynamic> config) {
    for (final profile in GestureProfiles.all) {
      final profileConfig = profile.toConfigMap();
      
      // Check if key values match (with some tolerance for floating point)
      final thresholdHighMatch = (config['threshold_high'] as double? ?? 0) == 
                                 (profileConfig['threshold_high'] as double? ?? 0);
      final thresholdLowMatch = (config['threshold_low'] as double? ?? 0) == 
                                (profileConfig['threshold_low'] as double? ?? 0);
      
      if (thresholdHighMatch && thresholdLowMatch) {
        return profile;
      }
    }
    
    // If no exact match found, return current profile
    return null;
  }
}