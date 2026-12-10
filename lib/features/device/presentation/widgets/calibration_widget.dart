import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../domain/services/calibration_ui_service.dart';
import '../controllers/calibration_controller.dart';
import '../controllers/device_controller.dart';
import 'calibration_connection_status_card.dart';
import 'calibration_instructions_card.dart';
import 'calibration_weight_input_card.dart';
import 'calibration_progress_card.dart';
import 'calibration_results_card.dart';
import 'calibration_error_card.dart';
import 'calibration_action_button.dart';

class CalibrationWidget extends ConsumerStatefulWidget {
  const CalibrationWidget({super.key});

  @override
  ConsumerState<CalibrationWidget> createState() => _CalibrationWidgetState();
}

class _CalibrationWidgetState extends ConsumerState<CalibrationWidget> {
  final TextEditingController _weightController = TextEditingController();
  final CalibrationUIService _uiService = CalibrationUIService();
  String? _weightError;

  @override
  void initState() {
    super.initState();

    // Initialize with default weight
    _weightController.text = BleConstants.calibrationMinWeight.toString();

    // Initialize calibration when widget loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The controller must hold exactly what the field shows
      _onWeightChanged();
      _initializeCalibration();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _initializeCalibration() async {
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevices = deviceState.connectedDevices;

    if (connectedDevices.isNotEmpty) {
      final deviceId = connectedDevices.first.id;
      final controller = ref.read(calibrationControllerProvider.notifier);
      await controller.initializeCalibration(deviceId);
    }
  }

  void _onWeightChanged() {
    final weight = _uiService.parseWeight(_weightController.text);
    final validation = _uiService.validateWeight(weight);

    // An invalid entry clears the controller's weight so Start stays blocked
    ref
        .read(calibrationControllerProvider.notifier)
        .setKnownWeight(validation.isValid ? weight : null);
    setState(() => _weightError = validation.errorMessage);
  }

  @override
  Widget build(BuildContext context) {
    final calibrationState = ref.watch(calibrationControllerProvider);
    final deviceState = ref.watch(deviceControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection Status Card
            CalibrationConnectionStatusCard(
              deviceState: deviceState,
              calibrationState: calibrationState,
            ),

            const SizedBox(height: AppSpacing.md),

            // Calibration Instructions
            CalibrationInstructionsCard(
              calibrationState: calibrationState,
            ),

            const SizedBox(height: AppSpacing.md),

            // Weight Input (for calibration phase)
            if (calibrationState.phase == CalibrationPhase.none ||
                calibrationState.shouldPlaceWeight)
              CalibrationWeightInputCard(
                calibrationState: calibrationState,
                weightController: _weightController,
                onWeightChanged: _onWeightChanged,
                weightError: _weightError,
              ),

            const SizedBox(height: AppSpacing.md),

            // Progress Indicator (during processing)
            if (calibrationState.isProcessing)
              CalibrationProgressCard(
                calibrationState: calibrationState,
              ),

            const SizedBox(height: AppSpacing.md),

            // Calibration Results (when completed)
            if (calibrationState.isCompleted &&
                calibrationState.calibrationData != null)
              CalibrationResultsCard(
                calibrationState: calibrationState,
              ),

            // Error Messages
            if (calibrationState.hasError)
              CalibrationErrorCard(
                calibrationState: calibrationState,
              ),

            const SizedBox(height: AppSpacing.xl),

            // Action Button
            CalibrationActionButton(
              calibrationState: calibrationState,
              onInitializeCalibration: _initializeCalibration,
              onActionPressed: (action) async {
                final controller = ref.read(calibrationControllerProvider.notifier);
                switch (action) {
                  case CalibrationAction.startTare:
                    await controller.startTare();
                    break;
                  case CalibrationAction.startCalibration:
                    await controller.startCalibration();
                    break;
                  case CalibrationAction.retry:
                    await controller.retryCalibration();
                    break;
                  case CalibrationAction.initialize:
                  case CalibrationAction.none:
                    // Handled by other callbacks
                    break;
                }
              },
            ),

            const SizedBox(height: AppSpacing.md), // Bottom padding for scroll
          ],
        ),
      ),
    );
  }

}
