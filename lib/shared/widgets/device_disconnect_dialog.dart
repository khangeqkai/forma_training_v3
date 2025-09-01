import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/responsive_helpers.dart';
import '../../core/constants/app_strings.dart';
import '../../features/device/domain/entities/ble_device_entity.dart';
import '../../features/device/presentation/controllers/device_controller.dart';

class DeviceDisconnectDialog extends ConsumerStatefulWidget {
  final BleDeviceEntity device;

  const DeviceDisconnectDialog({
    super.key,
    required this.device,
  });

  @override
  ConsumerState<DeviceDisconnectDialog> createState() =>
      _DeviceDisconnectDialogState();
}

class _DeviceDisconnectDialogState extends ConsumerState<DeviceDisconnectDialog> {
  bool _isDisconnecting = false;

  Future<void> _disconnectDevice() async {
    setState(() {
      _isDisconnecting = true;
    });

    try {
      await ref
          .read(deviceControllerProvider.notifier)
          .disconnectDevice(widget.device);
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      setState(() {
        _isDisconnecting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                minHeight: 200,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Disconnect Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.errorContainer.withValues(alpha: 0.3),
                            colorScheme.error.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.bluetooth_disabled,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      AppStrings.disconnectDevice,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Content
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: AppStrings.areYouSureDisconnect,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                          fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                        children: [
                          TextSpan(
                            text: ' ${widget.device.name}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                          const TextSpan(text: '?'),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Device info container
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.05),
                            colorScheme.secondary.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.fitness_center,
                              color: colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(context, 20),
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.device.name,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                    fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                        ResponsiveUtils.responsiveFontScale(context),
                                  ),
                                ),
                                if (widget.device.hasBatteryLevel) ...[
                                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.battery_std,
                                        color: colorScheme.primary.withValues(alpha: 0.7),
                                        size: ResponsiveUtils.responsiveIconSize(context, 14),
                                      ),
                                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                                      Text(
                                        widget.device.batteryLevelText,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                                          fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                                              ResponsiveUtils.responsiveFontScale(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Connected status indicator
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: colorScheme.primary,
                                  size: ResponsiveUtils.responsiveIconSize(context, 14),
                                ),
                                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                                Text(
                                  AppStrings.connected,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                                        ResponsiveUtils.responsiveFontScale(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Action Buttons
                    Row(
                      children: [
                        // Cancel Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isDisconnecting ? null : () => Navigator.of(context).pop(),
                            child: Text(
                              'Cancel',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Disconnect Button
                        Expanded(
                          child: FilledButton(
                            onPressed: _isDisconnecting ? null : _disconnectDevice,
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                            ),
                            child: _isDisconnecting
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onError),
                                    ),
                                  )
                                : Text(
                                    'Disconnect',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 10,
                                      color: colorScheme.onError,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}