import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import '../../data/datasources/ble_testing_datasource.dart';

part 'calibration_controller.g.dart';

@riverpod
class CalibrationController extends _$CalibrationController {
  Timer? _progressTimer;
  StreamSubscription<List<int>>? _statusSubscription;
  BleTestingDataSource? _dataSource;

  @override
  CalibrationEntity build() {
    // Clean up timers and subscriptions when controller is disposed
    ref.onDispose(() {
      _cleanup();
    });

    return const CalibrationEntity();
  }

  /// Initialize calibration with connected device
  Future<void> initializeCalibration(String deviceId) async {
    try {
      LoggerService.info('CalibrationController: Initializing calibration for device $deviceId');
      
      state = state.copyWith(
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );

      // Get the shared BLE data source
      _dataSource = BleTestingDataSource();
      await _dataSource!.initializeWithDevice(deviceId);

      // Check if device supports calibration
      if (!_dataSource!.hasCalibrationCharacteristics()) {
        throw Exception('Device does not support calibration features');
      }

      // Subscribe to status notifications
      _statusSubscription = await _dataSource!.subscribeToCalibrationStatus(_onStatusChanged);

      state = state.copyWith(
        isConnected: true,
        phase: CalibrationPhase.none,
        status: CalibrationStatus.idle,
        lastUpdated: DateTime.now(),
      );

      LoggerService.info('CalibrationController: Calibration initialized successfully');

    } catch (e) {
      LoggerService.error('CalibrationController: Failed to initialize calibration - $e');
      state = state.copyWith(
        isConnected: false,
        errorMessage: 'Failed to initialize calibration: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Set the known weight for calibration phase
  void setKnownWeight(double weightKg) {
    if (weightKg < BleConstants.calibrationMinWeight || weightKg > BleConstants.calibrationMaxWeight) {
      state = state.copyWith(
        errorMessage: 'Weight must be between ${BleConstants.calibrationMinWeight} and ${BleConstants.calibrationMaxWeight} kg',
      );
      return;
    }

    state = state.copyWith(
      knownWeight: weightKg,
      errorMessage: null,
    );
  }

  /// Start tare calibration phase (empty scale)
  Future<void> startTare() async {
    if (!state.canStartTare) {
      LoggerService.warning('CalibrationController: Cannot start tare - conditions not met');
      return;
    }

    try {
      LoggerService.info('CalibrationController: Starting tare calibration');

      // Check if data source is available
      if (_dataSource == null) {
        throw Exception('No device connection available. Please reconnect and try again.');
      }

      state = state.copyWith(
        phase: CalibrationPhase.tare,
        status: CalibrationStatus.tareProcessing,
        progress: 0.0,
        remainingSeconds: BleConstants.calibrationSamplingDuration.inSeconds,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );

      // Send tare command to device
      await _dataSource!.startTareCalibration();

      // Start progress timer for UI updates
      _startProgressTimer();

    } catch (e) {
      LoggerService.error('CalibrationController: Failed to start tare - $e');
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
      LoggerService.warning('CalibrationController: Cannot start calibration - conditions not met');
      return;
    }

    try {
      LoggerService.info('CalibrationController: Starting weight calibration with ${state.knownWeight}kg');

      // Check if data source is available
      if (_dataSource == null) {
        throw Exception('No device connection available. Please reconnect and try again.');
      }

      state = state.copyWith(
        phase: CalibrationPhase.calibration,
        status: CalibrationStatus.calibrationProcessing,
        progress: 0.0,
        remainingSeconds: BleConstants.calibrationSamplingDuration.inSeconds,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      );

      // Send calibration command to device
      await _dataSource!.startWeightCalibration(state.knownWeight);

      // Start progress timer for UI updates
      _startProgressTimer();

    } catch (e) {
      LoggerService.error('CalibrationController: Failed to start calibration - $e');
      state = state.copyWith(
        status: CalibrationStatus.error,
        errorMessage: 'Failed to start calibration: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Retry calibration from beginning
  Future<void> retryCalibration() async {
    LoggerService.info('CalibrationController: Retrying calibration');
    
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
    _stopProgressTimer();
    _statusSubscription?.cancel();
    _statusSubscription = null;
    
    // THIRD: Re-subscribe to status notifications if we have a data source
    // Note: This sends a BLE setNotifyValue(true) command to enable status notifications
    // The device will immediately send its current status, but we ignore it during retry
    if (_dataSource != null) {
      try {
        _statusSubscription = await _dataSource!.subscribeToCalibrationStatus((newStatus) {
          // Ignore status updates that would revert us back to completed state during retry
          if (state.phase == CalibrationPhase.none && 
              state.status == CalibrationStatus.idle && 
              newStatus == CalibrationStatus.calibrationComplete) {
            LoggerService.info('CalibrationController: Ignoring stale calibrationComplete status during retry');
            return;
          }
          _onStatusChanged(newStatus);
        });
      } catch (e) {
        LoggerService.error('CalibrationController: Failed to re-subscribe to status - $e');
      }
    }
  }

  /// Read final calibration data after successful completion
  Future<void> readCalibrationData() async {
    if (state.status != CalibrationStatus.calibrationComplete) {
      LoggerService.warning('CalibrationController: Cannot read data - calibration not completed');
      return;
    }

    try {
      LoggerService.info('CalibrationController: Reading calibration data');

      // Check if data source is available
      if (_dataSource == null) {
        throw Exception('No device connection available. Please reconnect and try again.');
      }

      final calibrationData = await _dataSource!.readCalibrationData();

      state = state.copyWith(
        calibrationData: calibrationData,
        phase: CalibrationPhase.completed,
        lastUpdated: DateTime.now(),
      );

      LoggerService.info('CalibrationController: Calibration data read successfully: ${calibrationData.summary}');

    } catch (e) {
      LoggerService.error('CalibrationController: Failed to read calibration data - $e');
      state = state.copyWith(
        errorMessage: 'Failed to read calibration data: ${e.toString()}',
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Handle status updates from device notifications
  void _onStatusChanged(CalibrationStatus newStatus) {
    LoggerService.info('CalibrationController: Status changed to ${newStatus.name}');

    final now = DateTime.now();

    // Handle status transitions
    switch (newStatus) {
      case CalibrationStatus.idle:
        // In API v3, idle status after tare processing means tare is complete
        if (state.phase == CalibrationPhase.tare && state.status == CalibrationStatus.tareProcessing) {
          _stopProgressTimer();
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
        _stopProgressTimer();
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
        _stopProgressTimer();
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

    _progressTimer = Timer.periodic(BleConstants.calibrationProgressInterval, (timer) {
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

    LoggerService.info('CalibrationController: Progress timer started for ${totalSeconds}s');
  }

  /// Stop progress timer
  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  /// Clean up resources
  void _cleanup() {
    LoggerService.info('CalibrationController: Cleaning up resources');
    
    _stopProgressTimer();
    
    _statusSubscription?.cancel();
    _statusSubscription = null;
    
    _dataSource?.cleanup();
    _dataSource = null;
  }
}

/// Provider for calibration state
