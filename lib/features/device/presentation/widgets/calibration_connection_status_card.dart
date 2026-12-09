import 'package:flutter/material.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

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
            size: AppIconSizes.md,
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
                    .withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                DeviceStrings.ready,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}