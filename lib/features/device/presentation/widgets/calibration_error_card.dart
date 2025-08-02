import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';

class CalibrationErrorCard extends StatelessWidget {
  final CalibrationEntity calibrationState;

  const CalibrationErrorCard({
    super.key,
    required this.calibrationState,
  });

  @override
  Widget build(BuildContext context) {
    if (calibrationState.errorMessage == null) return const SizedBox.shrink();

    return CalibrationGlassCard(
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Error',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  calibrationState.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}