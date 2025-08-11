import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/training_session_entity.dart';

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

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: AppEdgeInsets.md,
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.sensors,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hall Effect Sensors',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                // Current state indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'State: 0x${currentHallState.toRadixString(16).toUpperCase().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isBothReleased
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Simplified single trigger state
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.developer_board,
                  size: 32,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  'FormaDue',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)
                        : Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isBothReleased ? 'RELEASED' : 'TRIGGERED',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isBothReleased
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),


            ],
          ),
        ),
      ),
    ));
  }


}
