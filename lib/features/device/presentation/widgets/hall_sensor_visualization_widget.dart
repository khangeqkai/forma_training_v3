import 'package:flutter/material.dart';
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
    // According to documentation: 0x00=No Trigger, 0x01=Left Trigger, 0x02=Right Trigger
    final currentHallState = trainingState.currentHallSensorState;
    final isLeftTriggered = currentHallState == 0x01;
    final isRightTriggered = currentHallState == 0x02;
    final isBothReleased = currentHallState == 0x00;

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

            // Visual representation of sensors
            Row(
              children: [
                // Left sensor
                Expanded(
                  child: _buildHallSensorIndicator(
                    context,
                    'Left Sensor',
                    isLeftTriggered,
                    Icons.radio_button_checked,
                    Icons.radio_button_unchecked,
                  ),
                ),
                const SizedBox(width: 16),
                // Device representation
                Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.developer_board,
                        size: 24,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Forma',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Right sensor
                Expanded(
                  child: _buildHallSensorIndicator(
                    context,
                    'Right Sensor',
                    isRightTriggered,
                    Icons.radio_button_checked,
                    Icons.radio_button_unchecked,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Position tracking info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Position Tracking',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _buildPositionInfo(context, 'Current Position',
                      _getPositionDescription(currentHallState)),
                  const SizedBox(height: 4),
                  _buildPositionInfo(context, 'Data Format',
                      '6 bytes (weight + gesture + hall)'),
                  const SizedBox(height: 4),
                  _buildPositionInfo(
                      context, 'Sampling Rate', '60Hz synchronized'),
                ],
              ),
            ),

            // Configuration info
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
                      'Hall sensors detect magnetic field changes. Place magnets near sensors to trigger position detection. '
                      'Use for form analysis, range of motion tracking, and checkpoint detection.',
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

  Widget _buildHallSensorIndicator(
    BuildContext context,
    String label,
    bool isTriggered,
    IconData activeIcon,
    IconData inactiveIcon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isTriggered
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isTriggered
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: isTriggered ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            isTriggered ? activeIcon : inactiveIcon,
            size: 32,
            color: isTriggered
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isTriggered
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: isTriggered ? FontWeight.bold : FontWeight.normal,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            isTriggered ? 'TRIGGERED' : 'RELEASED',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isTriggered
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPositionInfo(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'monospace',
                ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _getPositionDescription(int hallState) {
    switch (hallState) {
      case 0x00:
        return 'Normal Position';
      case 0x01:
        return 'Left Position';
      case 0x02:
        return 'Right Position';
      default:
        return 'Unknown (0x${hallState.toRadixString(16).toUpperCase()})';
    }
  }
}
