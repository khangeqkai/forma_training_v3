import 'dart:async';
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/training_session_entity.dart';
import '../providers/ble_testing_providers.dart';
import 'device_controller.dart';

part 'training_mode_controller.g.dart';

@riverpod
class TrainingModeController extends _$TrainingModeController {
  StreamSubscription? _dataStreamSubscription;
  Timer? _uiUpdateTimer;
  final List<double> _dataBuffer = [];

  @override
  TrainingModeState build() {
    ref.onDispose(() {
      LoggerService.logSystemAction(
        action: 'training_controller_disposed',
        feature: 'training',
        result: 'cleanup_initiated',
        context: {
          'active_session': state.currentSession?.sessionId,
          'was_training_active': state.isTrainingActive,
        },
      );
      _cleanup();
    });
    
    return const TrainingModeState();
  }

  /// Initialize training mode with connected device
  Future<void> initializeWithDevice(String deviceId) async {
    final stopwatch = LoggerService.startPerformanceTracking('training_initialization', feature: 'training');
    
    LoggerService.logSystemAction(
      action: 'training_initialization',
      feature: 'training',
      context: {'device_id': deviceId},
      result: 'initiated',
    );
    
    try {
      // Check if device is connected
      final deviceState = ref.read(deviceControllerProvider);
      
      final connectedDevice = deviceState.connectedDevices
          .where((device) => device.id == deviceId)
          .firstOrNull;
      
      if (connectedDevice == null) {
        throw Exception('Device not connected');
      }

      LoggerService.logSystemAction(
        action: 'training_device_validation',
        feature: 'training',
        context: {
          'device_id': deviceId,
          'device_name': connectedDevice.name,
        },
        result: 'device_found',
      );

      // Check if training characteristics are available
      final hasCharacteristics = await _checkTrainingCharacteristics(deviceId);
      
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
      
      LoggerService.logBusinessEvent(
        event: 'training_device_initialized',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': deviceId,
          'device_name': connectedDevice.name,
          'training_capable': hasCharacteristics,
        },
      );
      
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
      
      LoggerService.logError(
        action: 'training_initialization',
        feature: 'training',
        errorMessage: 'Failed to initialize training with device',
        error: e,
        context: {
          'device_id': deviceId,
        },
      );
      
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
      LoggerService.logBusinessEvent(
        event: 'training_start_rejected',
        feature: 'training',
        result: 'already_active',
        context: {
          'device_id': deviceId,
          'is_training_active': state.isTrainingActive,
          'is_starting': state.isStarting,
        },
      );
      return;
    }

    // Generate correlation ID for this training session
    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    
    final stopwatch = LoggerService.startPerformanceTracking('training_session_start', feature: 'training');
    
    LoggerService.logBusinessEvent(
      event: 'training_session_start_requested',
      feature: 'training',
      result: 'initiated',
      context: {
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
    );
    
    try {
      state = state.copyWith(
        isStarting: true,
        errorMessage: null,
      );

      // Ensure BLE testing data source is initialized
      if (!state.isConnected || !state.hasCharacteristics) {
        LoggerService.logSystemAction(
          action: 'training_device_reinitialization',
          feature: 'training',
          context: {
            'device_id': deviceId,
            'is_connected': state.isConnected,
            'has_characteristics': state.hasCharacteristics,
          },
          result: 'initiated',
        );
        
        await initializeWithDevice(deviceId);
        if (!state.hasCharacteristics) {
          throw Exception('Training characteristics not available on device');
        }
      }
      
      // Double-check that we can access the data source
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      if (!bleTestingDataSource.hasTrainingCharacteristics()) {
        LoggerService.logSystemAction(
          action: 'training_characteristics_recovery',
          feature: 'training',
          context: {'device_id': deviceId},
          result: 'initiated',
        );
        
        await ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(deviceId);
        await Future.delayed(const Duration(milliseconds: 1000)); // Give more time for init
        
        if (!bleTestingDataSource.hasTrainingCharacteristics()) {
          throw Exception('Failed to initialize training characteristics in data source');
        }
      }

      // Send start command to training mode control characteristic
      await bleTestingDataSource.writeCharacteristic(
        BleConstants.trainingModeControlUuid,
        BleConstants.trainingModeStart.toString(),
      );

      // Create new training session
      final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      final session = TrainingSessionEntity(
        sessionId: sessionId,
        deviceId: deviceId,
        startTime: DateTime.now(),
        status: TrainingSessionStatus.starting,
      );

      // Set session context for correlation
      LoggerService.setSessionContext('training_session_id', sessionId);
      LoggerService.setSessionContext('training_device_id', deviceId);

      // Enable notifications for data stream
      await _enableDataStreamNotifications();

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: session,
        recentDataBuffer: [],
        lastGestureState: BleConstants.gestureNone,
        currentGestureState: BleConstants.gestureNone,
        recentGestureEvents: [],
        lastDataReceived: DateTime.now(),
      );

      // Start UI update timer
      _startUiUpdateTimer();

      LoggerService.endPerformanceTracking(
        stopwatch,
        'training_session_start',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': deviceId,
          'session_id': sessionId,
          'correlation_id': correlationId,
        },
      );

      LoggerService.logBusinessEvent(
        event: 'training_session_started',
        feature: 'training',
        result: 'success',
        context: {
          'session_id': sessionId,
          'device_id': deviceId,
          'start_time': session.startTime.toIso8601String(),
          'data_rate_hz': BleConstants.trainingDataFrequency,
          'correlation_id': correlationId,
        },
      );
      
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
      
      LoggerService.logError(
        action: 'training_session_start',
        feature: 'training',
        errorMessage: 'Failed to start training session',
        error: e,
        context: {
          'device_id': deviceId,
          'correlation_id': correlationId,
        },
      );
      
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
      LoggerService.logBusinessEvent(
        event: 'training_stop_rejected',
        feature: 'training',
        result: 'not_active',
        context: {
          'is_training_active': state.isTrainingActive,
          'is_stopping': state.isStopping,
        },
      );
      return;
    }

    LoggerService.logBusinessEvent(
      event: 'training_stop_initiated',
      feature: 'training',
      result: 'initiated',
      context: {
        'session_id': state.currentSession?.sessionId,
        'session_duration': state.currentSession?.duration.inSeconds,
      },
    );
    
    try {
      state = state.copyWith(
        isStopping: true,
        errorMessage: null,
      );

      // Disable notifications first
      await _disableDataStreamNotifications();

      // Send stop command to training mode control characteristic
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      await bleTestingDataSource.writeCharacteristic(
        BleConstants.trainingModeControlUuid,
        BleConstants.trainingModeStop.toString(),
      );

      // Update current session
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final completedSession = currentSession.copyWith(
          endTime: DateTime.now(),
          status: TrainingSessionStatus.completed,
        );

        state = state.copyWith(
          currentSession: completedSession,
        );
      }

      // Stop timers and cleanup
      _stopUiUpdateTimer();

      state = state.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
      );

      LoggerService.logBusinessEvent(
        event: 'training_session_stopped',
        feature: 'training',
        result: 'success',
        context: {
          'session_id': state.currentSession?.sessionId,
          'session_duration': state.currentSession?.duration.inSeconds,
          'total_samples': state.currentSession?.totalSamples,
          'gesture_events': state.currentSession?.totalGestureEvents,
        },
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_stop',
        feature: 'training',
        errorMessage: 'Failed to stop training mode',
        error: e,
        context: {
          'session_id': state.currentSession?.sessionId,
          'session_duration': state.currentSession?.duration.inSeconds,
        },
      );
      state = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
      );
    }
  }

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    if (data.length != BleConstants.trainingDataLength) {
      LoggerService.logSystemAction(
        action: 'training_data_validation',
        feature: 'training',
        result: 'invalid_length',
        context: {
          'data_length': data.length,
          'expected_length': BleConstants.trainingDataLength,
        },
      );
      return;
    }

    try {
      // Convert bytes to float (little-endian) - first 4 bytes are weight
      final buffer = Uint8List.fromList(data).buffer;
      final float = ByteData.view(buffer).getFloat32(0, Endian.little);
      
      // Extract gesture state from 5th byte
      final gestureState = data[4];
      
      // Extract hall sensor state from 6th byte (new in 6-byte format)
      final hallSensorState = data.length >= 6 ? data[5] : 0x00;

      // Validate data range
      if (float < BleConstants.trainingDataMinValue || 
          float > BleConstants.trainingDataMaxValue) {
        LoggerService.logSystemAction(
          action: 'training_data_validation',
          feature: 'training',
          result: 'out_of_range',
          context: {
            'value': float,
            'min_value': BleConstants.trainingDataMinValue,
            'max_value': BleConstants.trainingDataMaxValue,
          },
        );
        return;
      }

      // Detect gesture edge (0→1 transition)
      final previousGestureState = state.lastGestureState;
      final gestureEdgeDetected = previousGestureState == BleConstants.gestureNone && 
                                 gestureState == BleConstants.gestureFlipDetected;

      // Add to buffer
      _dataBuffer.add(float);

      // Limit buffer size
      if (_dataBuffer.length > BleConstants.maxTrainingDataPoints) {
        _dataBuffer.removeAt(0);
      }

      // Update current session if active
      final currentSession = state.currentSession;
      if (currentSession != null && state.isTrainingActive) {
        final timestamp = DateTime.now();
        final dataPoint = TrainingDataPointEntity(
          value: float,
          timestamp: timestamp,
          sequenceNumber: currentSession.totalSamples + 1,
          gestureState: gestureState,
        );

        final updatedDataPoints = List<TrainingDataPointEntity>.from(currentSession.dataPoints)
          ..add(dataPoint);

        // Limit session data points to prevent memory issues
        if (updatedDataPoints.length > BleConstants.maxTrainingDataPoints) {
          updatedDataPoints.removeAt(0);
        }

        // Handle gesture event detection
        List<DateTime> updatedGestureEventTimes = List.from(currentSession.gestureEventTimes);
        int totalGestureEvents = currentSession.totalGestureEvents;
        DateTime? lastGestureTime = currentSession.lastGestureTime;

        if (gestureEdgeDetected) {
          // New gesture detected
          updatedGestureEventTimes.add(timestamp);
          totalGestureEvents++;
          lastGestureTime = timestamp;

          // Keep only recent events (last 10 minutes)
          final cutoff = timestamp.subtract(const Duration(minutes: 10));
          updatedGestureEventTimes = updatedGestureEventTimes
              .where((time) => time.isAfter(cutoff))
              .toList();

          // Log gesture event
          LoggerService.logBusinessEvent(
            event: 'gesture_detected',
            feature: 'training',
            result: 'success',
            context: {
              'session_id': currentSession.sessionId,
              'gesture_type': 'flip',
              'gesture_count': totalGestureEvents,
              'weight_at_detection': float,
              'sequence_number': currentSession.totalSamples + 1,
            },
          );
        }

        final updatedSession = currentSession.copyWith(
          dataPoints: updatedDataPoints,
          currentValue: float,
          currentGestureState: gestureState,
          totalGestureEvents: totalGestureEvents,
          gestureEventTimes: updatedGestureEventTimes,
          lastGestureTime: lastGestureTime,
          totalSamples: currentSession.totalSamples + 1,
          status: TrainingSessionStatus.active,
        );

        // Update recent gesture events list for UI
        List<DateTime> recentGestureEvents = List.from(state.recentGestureEvents);
        if (gestureEdgeDetected) {
          recentGestureEvents.add(timestamp);
          // Keep only last 20 events for UI display
          if (recentGestureEvents.length > 20) {
            recentGestureEvents.removeAt(0);
          }
        }

        state = state.copyWith(
          currentSession: updatedSession,
          lastGestureState: previousGestureState,
          currentGestureState: gestureState,
          recentGestureEvents: recentGestureEvents,
          currentHallSensorState: hallSensorState,
          lastDataReceived: timestamp,
        );
      }

      LoggerService.debug('Training data received: weight=$float, gesture=$gestureState, hall=$hallSensorState (0x${hallSensorState.toRadixString(16).toUpperCase()})');
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_data_processing',
        feature: 'training',
        errorMessage: 'Error processing training data',
        error: e,
        context: {
          'data_length': data.length,
          'expected_length': BleConstants.trainingDataLength,
        },
      );
    }
  }

  /// Check if training characteristics are available
  Future<bool> _checkTrainingCharacteristics(String deviceId) async {
    try {
      LoggerService.info('TrainingModeController: Checking training characteristics for device $deviceId');
      
      // First ensure the BLE testing controller is initialized
      await ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(deviceId);
      
      // Wait a moment for initialization to complete
      await Future.delayed(const Duration(milliseconds: 1000)); // Increased delay
      
      // Check if training characteristics are available
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      final hasTrainingChars = bleTestingDataSource.hasTrainingCharacteristics();
      
      LoggerService.info('TrainingModeController: BLE data source hasTrainingCharacteristics: $hasTrainingChars');
      
      // If not found, let's try to trigger characteristic discovery
      if (!hasTrainingChars) {
        LoggerService.info('TrainingModeController: Training characteristics not found, triggering discovery...');
        await ref.read(bleTestingControllerProvider.notifier).discoverCharacteristics();
        await Future.delayed(const Duration(milliseconds: 500));
        
        final hasTrainingCharsAfterDiscovery = bleTestingDataSource.hasTrainingCharacteristics();
        LoggerService.info('TrainingModeController: After discovery - hasTrainingCharacteristics: $hasTrainingCharsAfterDiscovery');
        
        return hasTrainingCharsAfterDiscovery;
      }
      
      return hasTrainingChars;
      
    } catch (e) {
      LoggerService.warning('TrainingModeController: Training characteristics not available - $e');
      return false;
    }
  }

  /// Enable data stream notifications
  Future<void> _enableDataStreamNotifications() async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      
      // Enable notifications and listen for training data
      await bleTestingDataSource.enableTrainingDataNotifications(_handleTrainingData);
      
      LoggerService.logSystemAction(
        action: 'training_notifications_enabled',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': state.currentSession?.deviceId,
        },
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_notifications_enable',
        feature: 'training',
        errorMessage: 'Failed to enable training data notifications',
        error: e,
        context: {
          'device_id': state.currentSession?.deviceId,
        },
      );
      rethrow;
    }
  }

  /// Disable data stream notifications
  Future<void> _disableDataStreamNotifications() async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      await bleTestingDataSource.disableTrainingDataNotifications();
      
      await _dataStreamSubscription?.cancel();
      _dataStreamSubscription = null;
      
      LoggerService.logSystemAction(
        action: 'training_notifications_disabled',
        feature: 'training',
        result: 'success',
        context: {
          'device_id': state.currentSession?.deviceId,
        },
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_notifications_disable',
        feature: 'training',
        errorMessage: 'Failed to disable training data notifications',
        error: e,
        context: {
          'device_id': state.currentSession?.deviceId,
        },
      );
    }
  }

  /// Start UI update timer
  void _startUiUpdateTimer() {
    _uiUpdateTimer?.cancel();
    _uiUpdateTimer = Timer.periodic(BleConstants.trainingUiUpdateInterval, (_) {
      _updateRecentDataBuffer();
    });
  }

  /// Stop UI update timer
  void _stopUiUpdateTimer() {
    _uiUpdateTimer?.cancel();
    _uiUpdateTimer = null;
  }

  /// Update recent data buffer for UI display
  void _updateRecentDataBuffer() {
    if (_dataBuffer.isNotEmpty) {
      // Take last 10 seconds of data for UI display
      const uiBufferSize = BleConstants.trainingDataFrequency * 10; // 10 seconds at 60Hz
      final recentData = _dataBuffer.length > uiBufferSize
          ? _dataBuffer.sublist(_dataBuffer.length - uiBufferSize)
          : List<double>.from(_dataBuffer);

      state = state.copyWith(
        recentDataBuffer: recentData,
      );
    }
  }

  /// Cleanup resources
  void _cleanup() {
    _dataStreamSubscription?.cancel();
    _dataStreamSubscription = null;
    _uiUpdateTimer?.cancel();
    _uiUpdateTimer = null;
    _dataBuffer.clear();
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Get training session statistics
  TrainingSessionStats? getSessionStats() {
    final session = state.currentSession;
    return session?.statistics;
  }
}