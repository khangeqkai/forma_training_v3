import 'package:flutter/material.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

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
                  Icons.gesture,
                  color: AppColors.backgroundBottom,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  DeviceStrings.gestureDetection,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                // Live gesture indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isGestureActive
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGestureActive ? Icons.sensors : Icons.sensors_off,
                        size: AppIconSizes.sm,
                        color: isGestureActive
                            ? Theme.of(context).colorScheme.onError
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        isGestureActive ? 'ACTIVE' : 'IDLE',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isGestureActive
                                  ? Theme.of(context).colorScheme.onError
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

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
            const SizedBox(height: AppSpacing.sm),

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
);
  }

  Widget _buildGestureStatItem(
      BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppIconSizes.sm,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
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
