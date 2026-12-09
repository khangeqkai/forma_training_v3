import 'package:flutter/material.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

class CalibrationResultsCard extends StatelessWidget {
  final CalibrationEntity calibrationState;

  const CalibrationResultsCard({
    super.key,
    required this.calibrationState,
  });

  @override
  Widget build(BuildContext context) {
    final data = calibrationState.calibrationData!;

    return CalibrationGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                DeviceStrings.calibrationComplete,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildResultRow(context, 'Calibrated Weight',
              '${data.calibratedWeight.toStringAsFixed(2)} kg'),
          _buildResultRow(context, 'Calibration Factor',
              data.calibrationFactor.toStringAsFixed(2)),
          _buildResultRow(context, 'Zero Offset', data.zeroOffset.toString()),
          _buildResultRow(context, 'Raw Reading', data.rawReading.toString()),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: AppEdgeInsets.md,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppBorderRadius.sm),
            ),
            child: Text(
              DeviceStrings.calibrationSaved,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}