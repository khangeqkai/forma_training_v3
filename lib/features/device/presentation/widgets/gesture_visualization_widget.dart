import 'package:flutter/material.dart';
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
    final recentEvents = trainingState.recentGestureEvents;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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

            // Recent gesture events timeline
            if (recentEvents.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Recent Gesture Events',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 60,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _buildGestureTimeline(context, recentEvents),
              ),
            ],

            // Gesture detection help
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Perform flip gestures (rapid rotation) to test detection. '
                      'Minimum 1800°/sec rotation required.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildGestureTimeline(BuildContext context, List<DateTime> events) {
    if (events.isEmpty) {
      return Center(
        child: Text(
          'No recent gestures',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    final now = DateTime.now();

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      reverse: true, // Show most recent first
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[events.length - 1 - index]; // Reverse order
        final secondsAgo = now.difference(event).inSeconds;

        return Container(
          margin: const EdgeInsets.only(right: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${secondsAgo}s',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }
}
