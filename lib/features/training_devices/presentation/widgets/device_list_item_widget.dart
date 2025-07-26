import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_device_entity.dart';

class DeviceListItemWidget extends StatelessWidget {
  final TrainingDeviceEntity device;
  final VoidCallback onDelete;

  const DeviceListItemWidget({
    super.key,
    required this.device,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
              ),
              child: Row(
        children: [
          // Color indicator
          Container(
            width: ResponsiveUtils.responsiveSpacing(context, 8),
            height: ResponsiveUtils.responsiveSpacing(context, 40),
            decoration: BoxDecoration(
              color: device.color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          
          // Device info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nickname
                Text(
                  device.nickname,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
                
                // Size info
                Row(
                  children: [
                    Icon(
                      Icons.straighten,
                      size: ResponsiveUtils.responsiveIconSize(context, 16),
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                    Text(
                      '${device.sizeMm.toInt()}mm',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Delete button only (hidden for default devices)
          if (!device.isDefault)
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline,
                size: ResponsiveUtils.responsiveIconSize(context, 18),
                color: colorScheme.error,
              ),
              tooltip: 'Delete device',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}