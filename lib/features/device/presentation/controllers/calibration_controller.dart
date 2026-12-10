import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../data/datasources/ble_testing_datasource.dart';
import '../../domain/services/calibration_ui_service.dart';
import 'device_controller.dart';

part 'calibration_controller.g.dart';

@riverpod
class CalibrationController extends _$CalibrationController {
  Timer? _progressTimer;
  Timer? _timeoutTimer;
  String? _deviceId;
  StreamSubscription<List<int>>? _statusSubscription;
  BleTestingDataSource? _dataSource;
  final CalibrationUIService _validation = CalibrationUIService();

  @override
  CalibrationEntity build() {
    // Clean up timers and subscriptions when controller is disposed
    ref.onDispose(() {
      _cleanup();
    });

    // A device that leaves the connected list ends the calibration
    ref.listen(
      deviceControllerProvider.select((s) => s.connectedDevices),
      (_, devices) {
        final id = _deviceId;
        if (id == null || !state.isConnected) return;
        if (devices.any((d) => d.id == id)) return;
        _failCalibration('Device disconnected during calibration');
      },
    );

    return const CalibrationEntity();
  }

  /// Initialize calibration with connected device
  Future<void> initializeCalibration(String deviceId) async {
    try {
      state = state.copyWith(
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );

      _deviceId = deviceId;

      // Get the shared BLE data source
      _dataSource = BleTestingDataSource();
      await _dataSource!.initializeWithDevice(deviceId);

      // Check if device supports calibration
      if (!_dataSource!.hasCalibrationCharacteristics()) {
        throw Exception('Device does not support calibration features');
      }

      // Subscribe to status notifications; a subscription from an earlier
      // initialisation would otherwise keep delivering statuses as well
      await _statusSubscription?.cancel();
      _statusSubscription = null;
      _statusSubscription = await _dataSource!.subscribeToCalibrationStatus(
        _onStatusChanged,
        onError: _onStatusStreamError,
      );

      state = state.copyWith(
        isConnected: true,
        phase: CalibrationPhase.none,
        status: CalibrationStatus.idle,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isConnected: false,
        errorMessage: 'Failed to initialize calibration: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Set the known weight for the calibration phase. A null or out-of-range
  /// weight clears it, which keeps calibration from starting; the caller shows
  /// the reason next to the field.
  void setKnownWeight(double? weightKg) {
    final valid = _validation.validateWeight(weightKg).isValid;
    state = state.copyWith(knownWeight: valid ? weightKg! : 0.0);
  }

  /// Start tare calibration phase (empty scale)
  Future<void> startTare() async {
    if (!state.canStartTare) {
      return;
    }

    try {
      // Check if data source is available
      if (_dataSource == null) {
        throw Exception(
            'No device connection available. Please reconnect and try again.');
      }

      state = state.copyWith(
        phase: CalibrationPhase.tare,
        status: CalibrationStatus.tareProcessing,
        progress: 0.0,
        remainingSeconds: BleConstants.calibrationSamplingDuration.inSeconds,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );
      _startTimeoutTimer();

      // Send tare command to device
      await _dataSource!.startTareCalibration();

      // Start progress timer for UI updates
      _startProgressTimer();
    } catch (e) {
      _stopAllTimers();
      state = state.copyWith(
        status: CalibrationStatus.error,
        errorMessage: 'Failed to start tare: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Start calibration phase with known weight
  Future<void> startCalibration() async {
    if (!state.canStartCalibration) {
      return;
    }

    try {
      // Check if data source is available
      if (_dataSource == null) {
        throw Exception(
            'No device connection available. Please reconnect and try again.');
      }

      state = state.copyWith(
        phase: CalibrationPhase.calibration,
        status: CalibrationStatus.calibrationProcessing,
        progress: 0.0,
        remainingSeconds: BleConstants.calibrationSamplingDuration.inSeconds,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );
      _startTimeoutTimer();

      // Send calibration command to device
      await _dataSource!.startWeightCalibration(state.knownWeight);

      // Start progress timer for UI updates
      _startProgressTimer();
    } catch (e) {
      _stopAllTimers();
      state = state.copyWith(
        status: CalibrationStatus.error,
        errorMessage: 'Failed to start calibration: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Retry calibration from beginning
  Future<void> retryCalibration() async {
    // FIRST: Reset UI state immediately
    state = state.copyWith(
      phase: CalibrationPhase.none,
      status: CalibrationStatus.idle,
      progress: 0.0,
      remainingSeconds: 0,
      calibrationData: null,
      errorMessage: null,
      lastUpdated: DateTime.now(),
    );

    // SECOND: Clean up timers and subscriptions but keep data source connected
    _stopAllTimers();
    _statusSubscription?.cancel();
    _statusSubscription = null;

    // THIRD: Re-subscribe to status notifications if we have a data source
    // Note: This sends a BLE setNotifyValue(true) command to enable status notifications
    // The device will immediately send its current status, but we ignore it during retry
    if (_dataSource != null) {
      try {
        _statusSubscription = await _dataSource!.subscribeToCalibrationStatus(
          (newStatus) {
            // Ignore status updates that would revert us back to completed state during retry
            if (state.phase == CalibrationPhase.none &&
                state.status == CalibrationStatus.idle &&
                newStatus == CalibrationStatus.calibrationComplete) {
              return;
            }
            _onStatusChanged(newStatus);
          },
          onError: _onStatusStreamError,
        );
      } catch (e) {
        _onStatusStreamError(e);
      }
    }
  }

  /// Read final calibration data after successful completion
  Future<void> readCalibrationData() async {
    if (state.status != CalibrationStatus.calibrationComplete) {
      return;
    }

    try {
      // Check if data source is available
      if (_dataSource == null) {
        throw Exception(
            'No device connection available. Please reconnect and try again.');
      }

      final calibrationData = await _dataSource!.readCalibrationData();

      state = state.copyWith(
        calibrationData: calibrationData,
        phase: CalibrationPhase.completed,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to read calibration data: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Handle status updates from device notifications
  /// Handle async errors from the calibration status BLE stream (e.g. the
  /// device disconnecting mid-calibration). Surfaces the failure instead of
  /// letting it become an unhandled async exception.
  void _onStatusStreamError(Object error) {
    _failCalibration('Calibration connection lost: ${error.toString()}');
  }

  /// Ends a calibration that can no longer finish: stops the timers and moves
  /// to the error status with [message].
  void _failCalibration(String message) {
    _stopAllTimers();
    state = state.copyWith(
      isConnected: false,
      status: CalibrationStatus.error,
      progress: 0.0,
      remainingSeconds: 0,
      errorMessage: message,
      lastUpdated: DateTime.now(),
    );
  }

  /// Fails a calibration the device never answered within the timeout.
  void _startTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(BleConstants.calibrationTimeout, () {
      _timeoutTimer = null;
      if (!state.isProcessing) return;
      _stopProgressTimer();
      state = state.copyWith(
        status: CalibrationStatus.error,
        progress: 0.0,
        remainingSeconds: 0,
        errorMessage:
            'Calibration timed out: the device did not report a result. Check the connection and retry.',
        lastUpdated: DateTime.now(),
      );
    });
  }

  void _stopAllTimers() {
    _stopProgressTimer();
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
  }

  void _onStatusChanged(CalibrationStatus newStatus) {
    final now = DateTime.now();

    // Handle status transitions
    switch (newStatus) {
      case CalibrationStatus.idle:
        // In API v3, idle status after tare processing means tare is complete
        if (state.phase == CalibrationPhase.tare &&
            state.status == CalibrationStatus.tareProcessing) {
          _stopAllTimers();
          state = state.copyWith(
            status: newStatus,
            progress: 1.0,
            remainingSeconds: 0,
            lastUpdated: now,
          );
        } else {
          // Regular idle status
          state = state.copyWith(
            status: newStatus,
            lastUpdated: now,
          );
        }
        break;

      case CalibrationStatus.calibrationComplete:
        _stopAllTimers();
        state = state.copyWith(
          status: newStatus,
          progress: 1.0,
          remainingSeconds: 0,
          lastUpdated: now,
        );
        // Automatically read calibration data
        readCalibrationData();
        break;

      case CalibrationStatus.error:
        _stopAllTimers();
        state = state.copyWith(
          status: newStatus,
          progress: 0.0,
          remainingSeconds: 0,
          errorMessage: 'Calibration failed - device reported error',
          lastUpdated: now,
        );
        break;

      default:
        state = state.copyWith(
          status: newStatus,
          lastUpdated: now,
        );
    }
  }

  /// Start progress timer for sampling phases
  void _startProgressTimer() {
    _stopProgressTimer(); // Ensure no duplicate timers

    int elapsedSeconds = 0;
    final totalSeconds = BleConstants.calibrationSamplingDuration.inSeconds;

    _progressTimer =
        Timer.periodic(BleConstants.calibrationProgressInterval, (timer) {
      elapsedSeconds++;

      final progress = elapsedSeconds / totalSeconds;
      final remaining = totalSeconds - elapsedSeconds;

      state = state.copyWith(
        progress: progress.clamp(0.0, 1.0),
        remainingSeconds: remaining.clamp(0, totalSeconds),
      );

      // Stop timer when complete (device notifications handle status changes)
      if (elapsedSeconds >= totalSeconds) {
        _stopProgressTimer();
      }
    });

    // Progress timer started
  }

  /// Stop progress timer
  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  /// Clean up resources
  void _cleanup() {
    _stopAllTimers();

    _statusSubscription?.cancel();
    _statusSubscription = null;

    _dataSource?.cleanup();
    _dataSource = null;
  }
}

/// Provider for calibration state
