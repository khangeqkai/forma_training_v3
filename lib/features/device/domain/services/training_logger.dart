import '../../../../core/services/logger_service.dart';
import '../entities/training_session_entity.dart';

class TrainingLogger {
  /// Log training controller disposal
  static void logControllerDisposal(TrainingSessionEntity? session, bool isTrainingActive) {
    LoggerService.logSystemAction(
      action: 'training_controller_disposed',
      feature: 'training',
      result: 'cleanup_initiated',
      context: {
        'active_session': session?.sessionId,
        'was_training_active': isTrainingActive,
      },
    );
  }

  /// Log training initialization
  static void logInitialization(String deviceId, String correlationId) {
    LoggerService.logSystemAction(
      action: 'training_initialization',
      feature: 'training',
      context: {
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
      result: 'initiated',
    );
  }

  /// Log device validation success
  static void logDeviceValidation(String deviceId, String deviceName) {
    LoggerService.logSystemAction(
      action: 'training_device_validation',
      feature: 'training',
      context: {
        'device_id': deviceId,
        'device_name': deviceName,
      },
      result: 'device_found',
    );
  }

  /// Log initialization success
  static void logInitializationSuccess(String deviceId, String deviceName, bool hasCharacteristics, String correlationId) {
    LoggerService.logBusinessEvent(
      event: 'training_device_initialized',
      feature: 'training',
      result: 'success',
      context: {
        'device_id': deviceId,
        'device_name': deviceName,
        'training_capable': hasCharacteristics,
        'correlation_id': correlationId,
      },
    );
  }

  /// Log initialization failure
  static void logInitializationFailure(String deviceId, String error, String correlationId) {
    LoggerService.logError(
      action: 'training_initialization',
      feature: 'training',
      errorMessage: 'Failed to initialize training with device',
      error: error,
      context: {
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
    );
  }

  /// Log training start rejection
  static void logTrainingStartRejection(String deviceId, bool isTrainingActive, bool isStarting) {
    LoggerService.logBusinessEvent(
      event: 'training_start_rejected',
      feature: 'training',
      result: 'already_active',
      context: {
        'device_id': deviceId,
        'is_training_active': isTrainingActive,
        'is_starting': isStarting,
      },
    );
  }

  /// Log training session start requested
  static void logTrainingStartRequested(String deviceId, String correlationId) {
    LoggerService.logBusinessEvent(
      event: 'training_session_start_requested',
      feature: 'training',
      result: 'initiated',
      context: {
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
    );
  }

  /// Log device reinitialization
  static void logDeviceReinitialization(String deviceId, bool isConnected, bool hasCharacteristics) {
    LoggerService.logSystemAction(
      action: 'training_device_reinitialization',
      feature: 'training',
      context: {
        'device_id': deviceId,
        'is_connected': isConnected,
        'has_characteristics': hasCharacteristics,
      },
      result: 'initiated',
    );
  }

  /// Log characteristics recovery
  static void logCharacteristicsRecovery(String deviceId) {
    LoggerService.logSystemAction(
      action: 'training_characteristics_recovery',
      feature: 'training',
      context: {'device_id': deviceId},
      result: 'initiated',
    );
  }

  /// Log training session started
  static void logTrainingSessionStarted(TrainingSessionEntity session, String deviceId, String correlationId) {
    LoggerService.logBusinessEvent(
      event: 'training_session_started',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session.sessionId,
        'device_id': deviceId,
        'start_time': session.startTime.toIso8601String(),
        'data_rate_hz': 60, // BleConstants.trainingDataFrequency
        'correlation_id': correlationId,
      },
    );
  }

  /// Log training session start failure
  static void logTrainingStartFailure(String deviceId, String error, String correlationId) {
    LoggerService.logError(
      action: 'training_session_start',
      feature: 'training',
      errorMessage: 'Failed to start training session',
      error: error,
      context: {
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
    );
  }

  /// Log training stop rejection
  static void logTrainingStopRejection(bool isTrainingActive, bool isStopping) {
    LoggerService.logBusinessEvent(
      event: 'training_stop_rejected',
      feature: 'training',
      result: 'not_active',
      context: {
        'is_training_active': isTrainingActive,
        'is_stopping': isStopping,
      },
    );
  }

  /// Log training stop initiated
  static void logTrainingStopInitiated(String? sessionId, int? sessionDuration) {
    LoggerService.logBusinessEvent(
      event: 'training_stop_initiated',
      feature: 'training',
      result: 'initiated',
      context: {
        'session_id': sessionId,
        'session_duration': sessionDuration,
      },
    );
  }

  /// Log training session stopped
  static void logTrainingSessionStopped(TrainingSessionEntity? session) {
    LoggerService.logBusinessEvent(
      event: 'training_session_stopped',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session?.sessionId,
        'session_duration': session?.duration.inSeconds,
        'total_samples': session?.totalSamples,
        'gesture_events': session?.totalGestureEvents,
      },
    );
  }

  /// Log training stop failure
  static void logTrainingStopFailure(String? sessionId, int? sessionDuration, String error) {
    LoggerService.logError(
      action: 'training_stop',
      feature: 'training',
      errorMessage: 'Failed to stop training mode',
      error: error,
      context: {
        'session_id': sessionId,
        'session_duration': sessionDuration,
      },
    );
  }
}