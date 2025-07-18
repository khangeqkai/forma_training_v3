import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_session_controller.dart';
import '../../domain/services/training_logger.dart';
import '../../domain/services/training_ui_manager.dart';
import 'device_controller.dart';

part 'training_mode_controller.g.dart';

@riverpod
class TrainingModeController extends _$TrainingModeController {
  late final TrainingBleManager _bleManager;
  late final TrainingDataHandler _dataHandler;
  late final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager = TrainingUiManager();

  @override
  TrainingModeState build() {
    _bleManager = TrainingBleManager(ref);
    _dataHandler = TrainingDataHandler();
    _sessionController = TrainingSessionController();
    
    ref.onDispose(() {
      TrainingLogger.logControllerDisposal(state.currentSession, state.isTrainingActive);
      _cleanup();
    });
    
    return const TrainingModeState();
  }

  /// Initialize training mode with connected device
  Future<void> initializeWithDevice(String deviceId) async {
    final stopwatch = LoggerService.startPerformanceTracking('training_initialization', feature: 'training');
    final correlationId = LoggerService.generateCorrelationId();
    
    TrainingLogger.logInitialization(deviceId, correlationId);
    
    try {
      // Check if device is connected
      final deviceState = ref.read(deviceControllerProvider);
      
      final connectedDevice = deviceState.connectedDevices
          .where((device) => device.id == deviceId)
          .firstOrNull;
      
      if (connectedDevice == null) {
        throw Exception('Device not connected');
      }

      TrainingLogger.logDeviceValidation(deviceId, connectedDevice.name);

      // Check if training characteristics are available
      final hasCharacteristics = await _bleManager.checkTrainingCharacteristics(deviceId);
      
      state = state.copyWith(
        isConnected: true,
        hasCharacteristics: hasCharacteristics,
        errorMessage: null,
      );
      
      LoggerService.endPerformanceTracking(
        stopwatch,
        'training_initialization',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': deviceId,
          'device_name': connectedDevice.name,
          'has_characteristics': hasCharacteristics,
        },
      );
      
      TrainingLogger.logInitializationSuccess(deviceId, connectedDevice.name, hasCharacteristics, correlationId);
      
    } catch (e) {
      LoggerService.endPerformanceTracking(
        stopwatch,
        'training_initialization',
        feature: 'training',
        result: 'failed',
        context: {
          'device_id': deviceId,
          'error_message': e.toString(),
        },
      );
      
      TrainingLogger.logInitializationFailure(deviceId, e.toString(), correlationId);
      
      state = state.copyWith(
        isConnected: false,
        hasCharacteristics: false,
        errorMessage: 'Failed to initialize: $e',
      );
    }
  }

  /// Start training mode
  Future<void> startTrainingMode(String deviceId) async {
    if (state.isTrainingActive || state.isStarting) {
      TrainingLogger.logTrainingStartRejection(deviceId, state.isTrainingActive, state.isStarting);
      return;
    }

    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    final stopwatch = LoggerService.startPerformanceTracking('training_session_start', feature: 'training');
    
    TrainingLogger.logTrainingStartRequested(deviceId, correlationId);
    
    try {
      state = state.copyWith(isStarting: true, errorMessage: null);

      // Ensure device is ready for training
      await _ensureDeviceReady(deviceId);

      // Send start command and create session
      await _bleManager.sendStartCommand();
      final session = _sessionController.createSession(deviceId, correlationId);

      // Enable notifications and start UI updates
      await _bleManager.enableDataStreamNotifications(_handleTrainingData);
      _startUiUpdateTimer();

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: session,
        recentDataBuffer: [],
        lastGestureState: 0,
        currentGestureState: 0,
        recentGestureEvents: [],
        lastDataReceived: DateTime.now(),
      );

      LoggerService.endPerformanceTracking(
        stopwatch,
        'training_session_start',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': deviceId,
          'session_id': session.sessionId,
          'correlation_id': correlationId,
        },
      );

      TrainingLogger.logTrainingSessionStarted(session, deviceId, correlationId);
      
    } catch (e) {
      LoggerService.endPerformanceTracking(
        stopwatch,
        'training_session_start',
        feature: 'training',
        result: 'failed',
        context: {
          'device_id': deviceId,
          'error_message': e.toString(),
        },
      );
      
      TrainingLogger.logTrainingStartFailure(deviceId, e.toString(), correlationId);
      
      state = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to start training: $e',
      );
    }
  }

  /// Stop training mode
  Future<void> stopTrainingMode() async {
    if (!state.isTrainingActive || state.isStopping) {
      TrainingLogger.logTrainingStopRejection(state.isTrainingActive, state.isStopping);
      return;
    }

    TrainingLogger.logTrainingStopInitiated(
      state.currentSession?.sessionId,
      state.currentSession?.duration.inSeconds,
    );
    
    try {
      state = state.copyWith(isStopping: true, errorMessage: null);

      // Disable notifications and send stop command
      await _bleManager.disableDataStreamNotifications();
      await _bleManager.sendStopCommand();

      // Complete current session
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final completedSession = _sessionController.completeSession(currentSession);
        state = state.copyWith(currentSession: completedSession);
      }

      // Stop timers and cleanup
      _uiManager.stopUiUpdateTimer();

      state = state.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
      );

      TrainingLogger.logTrainingSessionStopped(state.currentSession);
      
    } catch (e) {
      TrainingLogger.logTrainingStopFailure(
        state.currentSession?.sessionId,
        state.currentSession?.duration.inSeconds,
        e.toString(),
      );
      state = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
      );
    }
  }

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    final updatedSession = _dataHandler.processTrainingData(
      data,
      state.currentSession,
      state.isTrainingActive,
      state.lastGestureState,
    );

    if (updatedSession != null) {
      final gestureDetected = updatedSession.currentGestureState != state.lastGestureState;
      final recentGestureEvents = _sessionController.updateRecentGestureEvents(
        state.recentGestureEvents,
        gestureDetected,
        DateTime.now(),
      );

      state = state.copyWith(
        currentSession: updatedSession,
        lastGestureState: state.currentGestureState,
        currentGestureState: updatedSession.currentGestureState,
        recentGestureEvents: recentGestureEvents,
        lastDataReceived: DateTime.now(),
      );
    }
  }

  /// Ensure device is ready for training
  Future<void> _ensureDeviceReady(String deviceId) async {
    if (!state.isConnected || !state.hasCharacteristics) {
      TrainingLogger.logDeviceReinitialization(deviceId, state.isConnected, state.hasCharacteristics);
      await initializeWithDevice(deviceId);
      if (!state.hasCharacteristics) {
        throw Exception('Training characteristics not available on device');
      }
    }
    
    if (!_bleManager.hasTrainingCharacteristics()) {
      TrainingLogger.logCharacteristicsRecovery(deviceId);
      await _bleManager.initializeBleTestingController(deviceId);
      
      if (!_bleManager.hasTrainingCharacteristics()) {
        throw Exception('Failed to initialize training characteristics in data source');
      }
    }
  }

  /// Start UI update timer
  void _startUiUpdateTimer() {
    _uiManager.startUiUpdateTimer(() => _updateRecentDataBuffer());
  }

  /// Update recent data buffer for UI display
  void _updateRecentDataBuffer() {
    final recentData = _dataHandler.getRecentDataBuffer();
    if (recentData.isNotEmpty) {
      state = state.copyWith(recentDataBuffer: recentData);
    }
  }

  /// Cleanup resources
  void _cleanup() {
    _bleManager.dispose();
    _uiManager.dispose();
    _dataHandler.clearDataBuffer();
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Get training session statistics
  TrainingSessionStats? getSessionStats() {
    return _sessionController.getSessionStats(state.currentSession);
  }
}