import '../../../../core/services/logger_service.dart';
import '../../domain/entities/training_session_entity.dart';

class TrainingSessionManager {
  /// Create a new training session
  TrainingSessionEntity createSession(String deviceId) {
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
    
    LoggerService.logBusinessEvent(
      event: 'training_session_created',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': sessionId,
        'device_id': deviceId,
      },
    );
    
    return session;
  }
  
  /// Update session status
  TrainingSessionEntity updateSessionStatus(
    TrainingSessionEntity session,
    TrainingSessionStatus status,
  ) {
    final updatedSession = session.copyWith(
      status: status,
      endTime: status == TrainingSessionStatus.completed ? DateTime.now() : null,
    );
    
    LoggerService.logBusinessEvent(
      event: 'training_session_status_updated',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session.sessionId,
        'device_id': session.deviceId,
        'old_status': session.status.name,
        'new_status': status.name,
      },
    );
    
    return updatedSession;
  }
  
  /// Calculate session statistics
  Map<String, dynamic> calculateSessionStats(TrainingSessionEntity session) {
    final now = DateTime.now();
    final duration = session.endTime?.difference(session.startTime) ?? 
                    now.difference(session.startTime);
    
    return {
      'session_id': session.sessionId,
      'device_id': session.deviceId,
      'duration_seconds': duration.inSeconds,
      'duration_minutes': duration.inMinutes,
      'status': session.status.name,
      'start_time': session.startTime.toIso8601String(),
      'end_time': session.endTime?.toIso8601String(),
    };
  }
  
  /// Log session start event
  void logSessionStart(TrainingSessionEntity session) {
    LoggerService.logBusinessEvent(
      event: 'training_session_started',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session.sessionId,
        'device_id': session.deviceId,
        'start_time': session.startTime.toIso8601String(),
      },
    );
  }
  
  /// Log session completion event
  void logSessionComplete(TrainingSessionEntity session) {
    final stats = calculateSessionStats(session);
    
    LoggerService.logBusinessEvent(
      event: 'training_session_completed',
      feature: 'training',
      result: 'success',
      context: stats,
    );
  }
  
  /// Log session error event
  void logSessionError(TrainingSessionEntity session, String error) {
    LoggerService.logBusinessEvent(
      event: 'training_session_error',
      feature: 'training',
      result: 'error',
      context: {
        'session_id': session.sessionId,
        'device_id': session.deviceId,
        'error_message': error,
        'duration_seconds': DateTime.now().difference(session.startTime).inSeconds,
      },
    );
  }
}