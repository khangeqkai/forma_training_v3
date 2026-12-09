import 'package:flutter/material.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

class CalibrationInstructionsCard extends StatelessWidget {
  final CalibrationEntity calibrationState;

  const CalibrationInstructionsCard({
    super.key,
    required this.calibrationState,
  });

  @override
  Widget build(BuildContext context) {
    return CalibrationGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                DeviceStrings.calibrationInstructions,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            calibrationState.currentInstruction,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (calibrationState.phase == CalibrationPhase.none) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              DeviceStrings.calibrationRequiresKnownWeight(BleConstants.calibrationRecommendedMin, BleConstants.calibrationRecommendedMax),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Text(
              DeviceStrings.calibrationProcessDuration,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}