import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/training_session_entity.dart';

class GestureVisualizationWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const GestureVisualizationWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    final session = trainingState.currentSession;
    if (session == null) return const SizedBox.shrink();

    final isGestureActive = trainingState.currentGestureState == 1;
    final lastGestureTime = session.lastGestureTime;
    final gestureRate = session.currentGestureRate;
    final totalGestures = session.totalGestureEvents;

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
                  Icons.gesture,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Gesture Detection',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                // Live gesture indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isGestureActive
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGestureActive ? Icons.sensors : Icons.sensors_off,
                        size: 16,
                        color: isGestureActive
                            ? Theme.of(context).colorScheme.onError
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isGestureActive ? 'ACTIVE' : 'IDLE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isGestureActive
                                  ? Theme.of(context).colorScheme.onError
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Gesture Statistics
            Row(
              children: [
                Expanded(
                  child: _buildGestureStatItem(
                    context,
                    'Total Gestures',
                    totalGestures.toString(),
                    Icons.touch_app,
                  ),
                ),
                Expanded(
                  child: _buildGestureStatItem(
                    context,
                    'Rate (per min)',
                    gestureRate.toStringAsFixed(1),
                    Icons.speed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Last gesture time
            if (lastGestureTime != null) ...[
              Row(
                children: [
                  Expanded(
                    child: _buildGestureStatItem(
                      context,
                      'Last Gesture',
                      _formatTime(lastGestureTime),
                      Icons.access_time,
                    ),
                  ),
                  Expanded(
                    child: _buildGestureStatItem(
                      context,
                      'State',
                      trainingState.currentGestureState.toString(),
                      Icons.info_outline,
                    ),
                  ),
                ],
              ),
            ],


            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildGestureStatItem(
      BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }


  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }
}
