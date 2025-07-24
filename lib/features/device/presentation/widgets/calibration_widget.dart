import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../domain/services/calibration_ui_service.dart';
import '../controllers/calibration_controller.dart';
import '../controllers/device_controller.dart';

class CalibrationWidget extends ConsumerStatefulWidget {
  const CalibrationWidget({super.key});

  @override
  ConsumerState<CalibrationWidget> createState() => _CalibrationWidgetState();
}

class _CalibrationWidgetState extends ConsumerState<CalibrationWidget> {
  final TextEditingController _weightController = TextEditingController();
  final CalibrationUIService _uiService = CalibrationUIService();

  @override
  void initState() {
    super.initState();

    // Initialize with default weight
    _weightController.text = BleConstants.calibrationRecommendedMin.toString();

    // Initialize calibration when widget loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    final weightText = _weightController.text;
    final weight = double.tryParse(weightText);

    // Validate weight using the UI service
    final validation = _uiService.validateWeight(weight);
    
    if (validation.isValid && weight != null) {
      final controller = ref.read(calibrationControllerProvider.notifier);
      controller.setKnownWeight(weight);
    }
  }

  @override
  Widget build(BuildContext context) {
    final calibrationState = ref.watch(calibrationControllerProvider);
    final deviceState = ref.watch(deviceControllerProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection Status Card
            _buildConnectionStatusCard(context, deviceState, calibrationState),

            const SizedBox(height: 16),

            // Calibration Instructions
            _buildInstructionsCard(context, calibrationState),

            const SizedBox(height: 16),

            // Weight Input (for calibration phase)
            if (calibrationState.phase == CalibrationPhase.none ||
                calibrationState.shouldPlaceWeight)
              _buildWeightInputCard(context, calibrationState),

            const SizedBox(height: 16),

            // Progress Indicator (during processing)
            if (calibrationState.isProcessing)
              _buildProgressCard(context, calibrationState),

            const SizedBox(height: 16),

            // Calibration Results (when completed)
            if (calibrationState.isCompleted &&
                calibrationState.calibrationData != null)
              _buildResultsCard(context, calibrationState),

            // Error Messages
            if (calibrationState.hasError)
              _buildErrorCard(context, calibrationState),

            const SizedBox(height: 32),

            // Action Button
            _buildActionButton(context, calibrationState),

            const SizedBox(height: 16), // Bottom padding for scroll
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatusCard(BuildContext context, dynamic deviceState,
      CalibrationEntity calibrationState) {
    final connectedDevices = deviceState.connectedDevices;
    final isConnected = connectedDevices.isNotEmpty;
    final deviceName =
        isConnected ? connectedDevices.first.name : 'Unknown Device';

    return Card(
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Row(
          children: [
            Icon(
              isConnected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              color: isConnected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isConnected
                        ? 'Connected to $deviceName'
                        : 'No Device Connected',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (isConnected)
                    Text(
                      calibrationState.status.message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
            ),
            if (isConnected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Ready',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsCard(
      BuildContext context, CalibrationEntity calibrationState) {
    return Card(
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Calibration Instructions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              calibrationState.currentInstruction,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (calibrationState.phase == CalibrationPhase.none) ...[
              const SizedBox(height: 8),
              Text(
                '• Calibration requires a precisely known weight (${BleConstants.calibrationRecommendedMin}-${BleConstants.calibrationRecommendedMax}kg recommended)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              Text(
                '• Process takes approximately 25-30 seconds total',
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

  Widget _buildWeightInputCard(
      BuildContext context, CalibrationEntity calibrationState) {
    return Card(
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Known Weight (kg)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              onChanged: (_) => _onWeightChanged(),
              decoration: InputDecoration(
                hintText: 'Enter weight in kg (e.g., 5.0)',
                suffixText: 'kg',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                errorText:
                    calibrationState.errorMessage?.contains('Weight') == true
                        ? calibrationState.errorMessage
                        : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Recommended range: ${BleConstants.calibrationRecommendedMin}-${BleConstants.calibrationRecommendedMax}kg',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(
      BuildContext context, CalibrationEntity calibrationState) {
    return Card(
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: calibrationState.progress,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    calibrationState.status.message,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${calibrationState.remainingSeconds}s',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: calibrationState.progress,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Progress: ${calibrationState.progressText}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard(
      BuildContext context, CalibrationEntity calibrationState) {
    final data = calibrationState.calibrationData!;

    return Card(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Calibration Complete!',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildResultRow(context, 'Calibrated Weight',
                '${data.calibratedWeight.toStringAsFixed(2)} kg'),
            _buildResultRow(context, 'Calibration Factor',
                data.calibrationFactor.toStringAsFixed(2)),
            _buildResultRow(context, 'Zero Offset', data.zeroOffset.toString()),
            _buildResultRow(context, 'Raw Reading', data.rawReading.toString()),
            const SizedBox(height: 12),
            Container(
              padding: AppEdgeInsets.sm,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Calibration data has been saved to device memory and will persist through power cycles.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(
      BuildContext context, CalibrationEntity calibrationState) {
    if (calibrationState.errorMessage == null) return const SizedBox.shrink();

    return Card(
      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 12),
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
                  const SizedBox(height: 4),
                  Text(
                    calibrationState.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, CalibrationEntity calibrationState) {
    final controller = ref.read(calibrationControllerProvider.notifier);
    final buttonText = calibrationState.nextActionText;
    final isEnabled = _getButtonEnabled(calibrationState);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isEnabled
            ? () => _handleButtonPress(controller, calibrationState)
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getButtonColor(context, calibrationState),
        ),
        child: calibrationState.isProcessing
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(buttonText),
                ],
              )
            : Text(buttonText),
      ),
    );
  }

  bool _getButtonEnabled(CalibrationEntity calibrationState) {
    return _uiService.shouldEnableActionButton(calibrationState);
  }

  Color? _getButtonColor(
      BuildContext context, CalibrationEntity calibrationState) {
    final colorType = _uiService.getButtonColorType(calibrationState);
    
    switch (colorType) {
      case CalibrationButtonColor.error:
        return Theme.of(context).colorScheme.secondary;
      case CalibrationButtonColor.success:
        return Theme.of(context).colorScheme.primary;
      case CalibrationButtonColor.primary:
        return null; // Use default theme color
    }
  }

  void _handleButtonPress(CalibrationController controller,
      CalibrationEntity calibrationState) async {
    final action = _uiService.getNextAction(calibrationState);
    
    switch (action) {
      case CalibrationAction.initialize:
        _initializeCalibration();
        break;
      case CalibrationAction.startTare:
        await controller.startTare();
        break;
      case CalibrationAction.startCalibration:
        await controller.startCalibration();
        break;
      case CalibrationAction.retry:
        await controller.retryCalibration();
        break;
      case CalibrationAction.none:
        // No action needed
        break;
    }
  }
}
