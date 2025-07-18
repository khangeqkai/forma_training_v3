import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_session_entity.dart';
import '../controllers/device_controller.dart';
import '../controllers/training_mode_controller.dart';

class TrainingTestWidget extends ConsumerWidget {
  const TrainingTestWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceState = ref.watch(deviceControllerProvider);
    final trainingState = ref.watch(trainingModeControllerProvider);
    final connectedDevices = deviceState.connectedDevices;
    final hasConnectedDevice = connectedDevices.isNotEmpty;

    // Auto-initialize with first connected device
    ref.listen(deviceControllerProvider, (previous, next) {
      if (next.connectedDevices.isNotEmpty && 
          (previous?.connectedDevices.isEmpty ?? true)) {
        final device = next.connectedDevices.first;
        ref.read(trainingModeControllerProvider.notifier).initializeWithDevice(device.id);
      }
    });

    // Initialize if we have connected devices but haven't initialized yet
    if (hasConnectedDevice && !trainingState.isConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check if widget is still mounted before using ref
        if (context.mounted && connectedDevices.isNotEmpty) {
          ref.read(trainingModeControllerProvider.notifier)
              .initializeWithDevice(connectedDevices.first.id);
        }
      });
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeaderCard(context, hasConnectedDevice, connectedDevices, trainingState),
            const SizedBox(height: 16),

            // No Device Warning
            if (!hasConnectedDevice) _buildNoDeviceWarning(context),

            // Training Control Section
            if (hasConnectedDevice && trainingState.isConnected) ...[
              _buildTrainingControlCard(context, ref, trainingState, connectedDevices.first.id),
              const SizedBox(height: 16),
            ],

            // Training Status Section
            if (trainingState.currentSession != null) ...[
              _buildTrainingStatusCard(context, trainingState),
              const SizedBox(height: 16),
            ],

            // Real-time Data Display
            if (trainingState.isTrainingActive) ...[
              _buildDataDisplayCard(context, trainingState),
              const SizedBox(height: 16),
            ],

            // Hall Sensor Visualization
            if (trainingState.isTrainingActive) ...[
              _buildHallSensorVisualizationCard(context, trainingState),
              const SizedBox(height: 16),
            ],

            // Gesture Detection Visualization
            if (trainingState.isTrainingActive) ...[
              _buildGestureVisualizationCard(context, trainingState),
              const SizedBox(height: 16),
            ],

            // Training Statistics
            if (trainingState.currentSession != null && trainingState.currentSession!.hasData) ...[
              _buildStatisticsCard(context, trainingState),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, bool hasConnectedDevice, 
      List<dynamic> connectedDevices, TrainingModeState trainingState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.fitness_center,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Training Test Mode',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                // Connection Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: hasConnectedDevice && trainingState.isConnected
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasConnectedDevice && trainingState.isConnected 
                          ? Icons.bluetooth_connected 
                          : Icons.bluetooth_disabled,
                        size: 16,
                        color: hasConnectedDevice && trainingState.isConnected
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasConnectedDevice && trainingState.isConnected 
                          ? 'Ready' 
                          : 'Not Ready',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: hasConnectedDevice && trainingState.isConnected
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Test the training mode functionality with real-time data streaming at 60Hz. '
              'This mode sends weight data, gesture detection, and hall sensor position data. '
              'Updated to 6-byte format: weight (4) + gesture (1) + hall sensor (1).',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Debug Mode Only',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                if (hasConnectedDevice)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Device: ${connectedDevices.first.name}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                if (trainingState.hasCharacteristics)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Training Ready',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                // Debug: Show current training state
                Consumer(
                  builder: (context, ref, child) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Debug: Connected:${trainingState.isConnected} Chars:${trainingState.hasCharacteristics}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
                // Manual retry button for debugging
                Consumer(
                  builder: (context, ref, child) => GestureDetector(
                    onTap: hasConnectedDevice ? () {
                      ref.read(trainingModeControllerProvider.notifier)
                          .initializeWithDevice(connectedDevices.first.id);
                    } : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Retry Init',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDeviceWarning(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No Device Connected',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Connect to a Forma device in the Production tab to test training mode.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainingControlCard(BuildContext context, WidgetRef ref, 
      TrainingModeState trainingState, String deviceId) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Training Control',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Control Buttons
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: trainingState.isTrainingActive || trainingState.isStarting || !trainingState.hasCharacteristics
                    ? null
                    : () => ref.read(trainingModeControllerProvider.notifier).startTrainingMode(deviceId),
                  icon: trainingState.isStarting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow),
                  label: Text(trainingState.isStarting ? 'Starting...' : 'Start Training'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: !trainingState.isTrainingActive || trainingState.isStopping
                    ? null
                    : () => ref.read(trainingModeControllerProvider.notifier).stopTrainingMode(),
                  icon: trainingState.isStopping
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.stop),
                  label: Text(trainingState.isStopping ? 'Stopping...' : 'Stop Training'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                ),
              ],
            ),
            
            // Training Status
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: trainingState.isTrainingActive
                  ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    trainingState.isTrainingActive ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: trainingState.isTrainingActive
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    trainingState.isTrainingActive ? 'Training Active' : 'Training Inactive',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: trainingState.isTrainingActive
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            
            // Error Display
            if (trainingState.errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 16,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        trainingState.errorMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => ref.read(trainingModeControllerProvider.notifier).clearError(),
                      icon: Icon(
                        Icons.close,
                        size: 16,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingStatusCard(BuildContext context, TrainingModeState trainingState) {
    final session = trainingState.currentSession!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Training Session',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Session Info
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Duration',
                    _formatDuration(session.duration),
                    Icons.timer,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Status',
                    session.status.name.toUpperCase(),
                    Icons.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Samples',
                    session.totalSamples.toString(),
                    Icons.data_usage,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Data Rate',
                    '${session.dataRate.toStringAsFixed(1)} Hz',
                    Icons.speed,
                  ),
                ),
              ],
            ),
            
            // Current Value (if active)
            if (trainingState.isTrainingActive) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'Current Value',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.currentValue.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataDisplayCard(BuildContext context, TrainingModeState trainingState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.show_chart,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Real-time Data Stream',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '60 Hz',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Data visualization placeholder
            Container(
              height: 140,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.graphic_eq,
                    size: 40,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Live Data Visualization',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Buffer: ${trainingState.recentDataBuffer.length} points',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            // Last data received
            if (trainingState.lastDataReceived != null) ...[
              const SizedBox(height: 12),
              Text(
                'Last data: ${_formatTime(trainingState.lastDataReceived!)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context, TrainingModeState trainingState) {
    final stats = trainingState.currentSession!.statistics;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Session Statistics',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(context, 'Min', stats.min.toStringAsFixed(2)),
                ),
                Expanded(
                  child: _buildStatItem(context, 'Max', stats.max.toStringAsFixed(2)),
                ),
                Expanded(
                  child: _buildStatItem(context, 'Avg', stats.average.toStringAsFixed(2)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(context, 'Gestures', stats.gestureEventCount.toString()),
                ),
                Expanded(
                  child: _buildStatItem(context, 'G/Min', stats.gestureRate.toStringAsFixed(1)),
                ),
                Expanded(
                  child: _buildStatItem(context, 'Samples', stats.sampleCount.toString()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value, IconData icon) {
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
           '${dateTime.minute.toString().padLeft(2, '0')}:'
           '${dateTime.second.toString().padLeft(2, '0')}';
  }

  Widget _buildGestureVisualizationCard(BuildContext context, TrainingModeState trainingState) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                              : Theme.of(context).colorScheme.onSurfaceVariant,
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
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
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
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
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

  Widget _buildGestureStatItem(BuildContext context, String label, String value, IconData icon) {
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

  Widget _buildHallSensorVisualizationCard(BuildContext context, TrainingModeState trainingState) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                          : Theme.of(context).colorScheme.onPrimaryContainer,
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
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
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
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                  _buildPositionInfo(context, 'Current Position', _getPositionDescription(currentHallState)),
                  const SizedBox(height: 4),
                  _buildPositionInfo(context, 'Data Format', '6 bytes (weight + gesture + hall)'),
                  const SizedBox(height: 4),
                  _buildPositionInfo(context, 'Sampling Rate', '60Hz synchronized'),
                ],
              ),
            ),
            
            // Configuration info
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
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
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w500,
            fontFamily: 'monospace',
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