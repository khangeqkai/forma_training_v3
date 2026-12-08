import 'package:flutter/material.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/typography.dart';

class CalibrationConnectionStatusCard extends StatelessWidget {
  final dynamic deviceState;
  final CalibrationEntity calibrationState;

  const CalibrationConnectionStatusCard({
    super.key,
    required this.deviceState,
    required this.calibrationState,
  });

  @override
  Widget build(BuildContext context) {
    final connectedDevices = deviceState.connectedDevices;
    final isConnected = connectedDevices.isNotEmpty;
    final deviceName =
        isConnected ? connectedDevices.first.name : 'Unknown Device';

    return CalibrationGlassCard(
      child: Row(
        children: [
          Icon(
            isConnected
                ? Icons.bluetooth_connected
                : Icons.bluetooth_disabled,
            color: isConnected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.error,
            size: AppIconSizes.medium,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConnected
                      ? 'Connected to $deviceName'
                      : 'No Device Connected',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (isConnected)
                  Text(
                    calibrationState.status.message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
          ),
          if (isConnected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppBorderRadius.small),
              ),
              child: Text(
                'Ready',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: GridTypography.size16,
                  height: GridTypography.height16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}