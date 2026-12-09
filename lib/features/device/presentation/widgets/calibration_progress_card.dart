import 'package:flutter/material.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

class CalibrationProgressCard extends StatelessWidget {
  final CalibrationEntity calibrationState;

  const CalibrationProgressCard({
    super.key,
    required this.calibrationState,
  });

  @override
  Widget build(BuildContext context) {
    return CalibrationGlassCard(
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: AppSpacing.md,
                height: AppSpacing.md,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: calibrationState.progress,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  calibrationState.status.message,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${calibrationState.remainingSeconds}s',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: calibrationState.progress,
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            DeviceStrings.progressOf(calibrationState.progressText),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}