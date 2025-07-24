import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_session_entity.dart';
import '../controllers/device_controller.dart';
import '../controllers/training_mode_controller.dart';
import 'training_connection_header_widget.dart';
import 'training_control_widget.dart';
import 'training_status_widget.dart';
import 'training_data_display_widget.dart';
import 'gesture_visualization_widget.dart';
import 'hall_sensor_visualization_widget.dart';
import 'training_statistics_widget.dart';
import 'no_device_warning_widget.dart';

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
        ref
            .read(trainingModeControllerProvider.notifier)
            .initializeWithDevice(device.id);
      }
    });

    // Initialize if we have connected devices but haven't initialized yet
    if (hasConnectedDevice && !trainingState.isConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check if widget is still mounted before using ref
        if (context.mounted && connectedDevices.isNotEmpty) {
          ref
              .read(trainingModeControllerProvider.notifier)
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
            TrainingConnectionHeaderWidget(
              hasConnectedDevice: hasConnectedDevice,
              connectedDevices: connectedDevices,
              trainingState: trainingState,
            ),
            const SizedBox(height: 16),

            // No Device Warning
            if (!hasConnectedDevice) const NoDeviceWarningWidget(),

            // Training Control Section
            if (hasConnectedDevice && trainingState.isConnected) ...[
              TrainingControlWidget(
                trainingState: trainingState,
                deviceId: connectedDevices.first.id,
              ),
              const SizedBox(height: 16),
            ],

            // Training Status Section
            if (trainingState.currentSession != null) ...[
              TrainingStatusWidget(trainingState: trainingState),
              const SizedBox(height: 16),
            ],

            // Real-time Data Display
            if (trainingState.isTrainingActive) ...[
              TrainingDataDisplayWidget(trainingState: trainingState),
              const SizedBox(height: 16),
            ],

            // Hall Sensor Visualization
            if (trainingState.isTrainingActive) ...[
              HallSensorVisualizationWidget(trainingState: trainingState),
              const SizedBox(height: 16),
            ],

            // Gesture Detection Visualization
            if (trainingState.isTrainingActive) ...[
              GestureVisualizationWidget(trainingState: trainingState),
              const SizedBox(height: 16),
            ],

            // Training Statistics
            if (trainingState.currentSession != null &&
                trainingState.currentSession!.hasData) ...[
              TrainingStatisticsWidget(trainingState: trainingState),
            ],
          ],
        ),
      ),
    );
  }
}
