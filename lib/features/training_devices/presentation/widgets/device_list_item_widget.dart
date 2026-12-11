import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../domain/entities/training_device_entity.dart';
import '../controllers/training_device_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../training_devices_strings.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

import '../../../../core/widgets/list_group.dart';

class DeviceListItemWidget extends ConsumerWidget {
  final TrainingDeviceEntity device;

  // Colour dot of the edge or board (on the 8-point grid).
  static const double _dotSize = 16;
  static const double _dialogMaxWidth = 416;

  const DeviceListItemWidget({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // The standard device can't be deleted, so it has no delete button
    final deletable = device.id != '00000000-0000-0000-0000-000000000001';

    return ListRow(
      title: device.nickname,
      leading: Container(
        width: _dotSize,
        height: _dotSize,
        decoration: BoxDecoration(color: device.color, shape: BoxShape.circle),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            TrainingDevicesStrings.sizeMm(device.sizeMm.toInt()),
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.primary.withValues(alpha: AppOpacity.x70),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (deletable)
            IconButton(
              onPressed: () => _showDeleteConfirmation(context, ref),
              tooltip: TrainingDevicesStrings.deleteDeviceNamed(device.nickname),
              icon: Icon(
                Icons.delete_outline,
                color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                size: AppIconSizes.md,
              ),
            ),
        ],
      ),
    );
  }


  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showGlassDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        
        return GlassDialog(
          maxWidth: _dialogMaxWidth,
          minHeight: AppComponentHeights.dialogMinimum,
          maxHeight: MediaQuery.of(dialogContext).size.height * 0.8,
          child: Padding(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
                    Icons.warning_rounded,
                    color: colorScheme.error,
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                  ),
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Device Name Title
                Text(
                  device.nickname,
                  style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Device Info and Warning
                Column(
                  children: [
                    // Device color and size info
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                      decoration: BoxDecoration(
                        color: device.color.withValues(alpha: AppOpacity.x20),
                        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                        border: Border.all(
                          color: device.color.withValues(alpha: AppOpacity.x40),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: AppIconSizes.md,
                            height: AppIconSizes.md,
                            decoration: BoxDecoration(
                              color: device.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
                                width: AppBorderWidth.thick,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.shadow.withValues(alpha: AppOpacity.x20),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                          Text(
                            TrainingDevicesStrings.sizeMm(device.sizeMm.toInt()),
                            style: Theme.of(dialogContext).textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Warning message
                    Text(
                      TrainingDevicesStrings.deleteDeviceWarning,
                      style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Action Buttons
                Row(
                  children: [
                    // Cancel Button - Material 3 Outlined Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text(AppStrings.cancel),
                      ),
                    ),
                    
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Delete Button - Material 3 Filled Button with error color
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _confirmDelete(dialogContext, context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          foregroundColor: colorScheme.onError,
                        ),
                        child: const Text(AppStrings.delete),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext dialogContext, BuildContext context, WidgetRef ref) async {
    Navigator.of(dialogContext).pop();
    
    final success = await ref
        .read(trainingDeviceControllerProvider.notifier)
        .deleteDevice(device.id);
        
    if (context.mounted) {
      if (success) {
        SnackBarService.showSuccess(
          context,
          TrainingDevicesStrings.deviceDeleted,
        );
      } else {
        final error = ref.read(trainingDeviceControllerProvider).error;
        SnackBarService.showError(
          context,
          error ?? TrainingDevicesStrings.deleteFailed,
        );
      }
    }
  }
}
