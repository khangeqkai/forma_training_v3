import 'package:flutter/material.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

class HallSensorVisualizationWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const HallSensorVisualizationWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    // Get real hall sensor state from training state
    // New 3-byte format: 0x00=No Trigger, 0x01=Any Trigger (simplified binary state)
    final currentHallState = trainingState.currentHallSensorState;
    final isBothReleased = currentHallState == 0x00;

    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.lg,
padding: AppEdgeInsets.md,
child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(
                  Icons.sensors,
                  color: AppColors.backgroundBottom,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  DeviceStrings.hallEffectSensors,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                // Current state indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : AppColors.backgroundTop,
                    borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                  ),
                  child: Text(
                    DeviceStrings.hallState(currentHallState.toRadixString(16).toUpperCase().padLeft(2, '0')),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: isBothReleased
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'monospace',
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Simplified single trigger state
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.developer_board,
                  size: AppIconSizes.lg,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  DeviceStrings.formadue,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: AppSpacing.md,
                  height: AppSpacing.md,
                  decoration: BoxDecoration(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30)
                        : Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                      width: 2,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  isBothReleased ? 'RELEASED' : 'TRIGGERED',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),


            ],
          ),
);
  }


}
