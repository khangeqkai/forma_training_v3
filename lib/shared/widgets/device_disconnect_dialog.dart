import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../features/device/domain/entities/ble_device_entity.dart';
import '../../features/device/presentation/controllers/device_controller.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/theme/app_theme.dart';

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
  String? _error;

  static const double _maxWidth = 448;

  Future<void> _disconnectDevice() async {
    setState(() {
      _isDisconnecting = true;
      _error = null;
    });

    String? failure;
    try {
      failure = await ref
          .read(deviceControllerProvider.notifier)
          .disconnectDevice(widget.device);
    } catch (error) {
      failure = error.toString();
    }
    if (!mounted) return;

    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    // Stay open so the user sees why and can try again
    setState(() {
      _isDisconnecting = false;
      _error = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GlassDialog(
      maxWidth: _maxWidth,
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Disconnect Icon
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x30),
                    colorScheme.error.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.bluetooth_disabled,
                color: colorScheme.error,
                size: AppIconSizes.lg,
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Title
            Text(
              AppStrings.disconnectDevice,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            // Content
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: AppStrings.areYouSureDisconnect,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                children: [
                  TextSpan(
                    text: ' ${widget.device.name}',
                    style: TextStyle(
                      fontWeight: AppFontWeight.emphasis,
                      color: colorScheme.primary,
                    ),
                  ),
                  const TextSpan(text: '?'),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Device info container
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withValues(alpha: AppOpacity.x05),
                    AppColors.backgroundBottom.withValues(alpha: AppOpacity.x05),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: colorScheme.primary,
                      size: AppIconSizes.md,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.device.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: AppFontWeight.emphasis,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (widget.device.hasBatteryLevel) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Icon(
                                Icons.battery_std,
                                color: colorScheme.primary.withValues(alpha: AppOpacity.x70),
                                size: AppIconSizes.sm,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                widget.device.batteryLevelText,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: colorScheme.primary,
                          size: AppIconSizes.sm,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          AppStrings.connected,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: AppFontWeight.emphasis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: AppSpacing.lg),
            
            // Action Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isDisconnecting ? null : () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                
                const SizedBox(width: AppSpacing.md),
                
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
                            width: AppIconSizes.md,
                            height: AppIconSizes.md,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onError),
                            ),
                          )
                        : const Text(
                            AppStrings.disconnect,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}