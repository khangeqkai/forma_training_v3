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
      LoggerService.info('TrainingModeController: Disposing controller');
      _cleanup();
    });
    
    return const TrainingModeState();
  }

  /// Initialize training mode with connected device
  Future<void> initializeWithDevice(String deviceId) async {
    LoggerService.info('TrainingModeController: Initializing with device $deviceId');
    
    try {
      // Check if device is connected
      final deviceState = ref.read(deviceControllerProvider);
      
      final connectedDevice = deviceState.connectedDevices
          .where((device) => device.id == deviceId)
          .firstOrNull;
      
      if (connectedDevice == null) {
        throw Exception('Device not connected');
      }

      LoggerService.info('TrainingModeController: Found connected device: ${connectedDevice.name}');

      // Check if training characteristics are available
      final hasCharacteristics = await _checkTrainingCharacteristics(deviceId);
      
      LoggerService.info('TrainingModeController: Training characteristics available: $hasCharacteristics');
      
      state = state.copyWith(
        isConnected: true,
        hasCharacteristics: hasCharacteristics,
        errorMessage: null,
      );
      
      LoggerService.info('TrainingModeController: Initialization completed - hasCharacteristics: $hasCharacteristics');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Initialization failed - $e');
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
      LoggerService.warning('TrainingModeController: Training already active or starting');
      return;
    }

    LoggerService.info('TrainingModeController: Starting training mode');
    
    try {
      state = state.copyWith(
        isStarting: true,
        errorMessage: null,
      );

      // Ensure BLE testing data source is initialized
      if (!state.isConnected || !state.hasCharacteristics) {
        LoggerService.info('TrainingModeController: Initializing device connection...');
        await initializeWithDevice(deviceId);
        if (!state.hasCharacteristics) {
          throw Exception('Training characteristics not available on device');
        }
      }
      
      // Double-check that we can access the data source
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      if (!bleTestingDataSource.hasTrainingCharacteristics()) {
        LoggerService.warning('TrainingModeController: Data source missing characteristics, re-initializing...');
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

      // Enable notifications for data stream
      await _enableDataStreamNotifications();

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: session,
        recentDataBuffer: [],
        lastDataReceived: DateTime.now(),
      );

      // Start UI update timer
      _startUiUpdateTimer();

      LoggerService.info('TrainingModeController: Training mode started successfully');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Failed to start training mode - $e');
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
      LoggerService.warning('TrainingModeController: Training not active or already stopping');
      return;
    }

    LoggerService.info('TrainingModeController: Stopping training mode');
    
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

      LoggerService.info('TrainingModeController: Training mode stopped successfully');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Failed to stop training mode - $e');
      state = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
      );
    }
  }

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    if (data.length != BleConstants.trainingDataLength) {
      LoggerService.warning('TrainingModeController: Invalid data length: ${data.length}');
      return;
    }

    try {
      // Convert bytes to float (little-endian)
      final buffer = Uint8List.fromList(data).buffer;
      final float = ByteData.view(buffer).getFloat32(0, Endian.little);

      // Validate data range
      if (float < BleConstants.trainingDataMinValue || 
          float > BleConstants.trainingDataMaxValue) {
        LoggerService.warning('TrainingModeController: Data out of range: $float');
        return;
      }

      // Add to buffer
      _dataBuffer.add(float);

      // Limit buffer size
      if (_dataBuffer.length > BleConstants.maxTrainingDataPoints) {
        _dataBuffer.removeAt(0);
      }

      // Update current session if active
      final currentSession = state.currentSession;
      if (currentSession != null && state.isTrainingActive) {
        final dataPoint = TrainingDataPointEntity(
          value: float,
          timestamp: DateTime.now(),
          sequenceNumber: currentSession.totalSamples + 1,
        );

        final updatedDataPoints = List<TrainingDataPointEntity>.from(currentSession.dataPoints)
          ..add(dataPoint);

        // Limit session data points to prevent memory issues
        if (updatedDataPoints.length > BleConstants.maxTrainingDataPoints) {
          updatedDataPoints.removeAt(0);
        }

        final updatedSession = currentSession.copyWith(
          dataPoints: updatedDataPoints,
          currentValue: float,
          totalSamples: currentSession.totalSamples + 1,
          status: TrainingSessionStatus.active,
        );

        state = state.copyWith(
          currentSession: updatedSession,
          lastDataReceived: DateTime.now(),
        );
      }

      LoggerService.debug('TrainingModeController: Received data: $float');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Error processing training data - $e');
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
      
      LoggerService.info('TrainingModeController: Data stream notifications enabled');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Failed to enable notifications - $e');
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
      
      LoggerService.info('TrainingModeController: Data stream notifications disabled');
      
    } catch (e) {
      LoggerService.error('TrainingModeController: Failed to disable notifications - $e');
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