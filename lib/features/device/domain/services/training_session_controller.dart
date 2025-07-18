import '../../../../core/services/logger_service.dart';
import '../entities/training_session_entity.dart';
import 'training_session_manager.dart';

class TrainingSessionController {
  final TrainingSessionManager _sessionManager = TrainingSessionManager();
  
  /// Create a new training session
  TrainingSessionEntity createSession(String deviceId, String correlationId) {
    final session = _sessionManager.createSession(deviceId);
    
    LoggerService.logBusinessEvent(
      event: 'training_session_created',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session.sessionId,
        'device_id': deviceId,
        'correlation_id': correlationId,
      },
    );
    
    return session;
  }

  /// Complete a training session
  TrainingSessionEntity completeSession(TrainingSessionEntity session) {
    final completedSession = session.copyWith(
      endTime: DateTime.now(),
      status: TrainingSessionStatus.completed,
    );

    LoggerService.logBusinessEvent(
      event: 'training_session_completed',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': session.sessionId,
        'session_duration': completedSession.duration.inSeconds,
        'total_samples': completedSession.totalSamples,
        'gesture_events': completedSession.totalGestureEvents,
      },
    );

    return completedSession;
  }

  /// Update recent gesture events for UI
  List<DateTime> updateRecentGestureEvents(
    List<DateTime> currentEvents,
    bool gestureDetected,
    DateTime timestamp,
  ) {
    if (!gestureDetected) return currentEvents;
    
    final updatedEvents = List<DateTime>.from(currentEvents)..add(timestamp);
    
    // Keep only last 20 events for UI display
    if (updatedEvents.length > 20) {
      updatedEvents.removeAt(0);
    }
    
    return updatedEvents;
  }

  /// Get training session statistics
  TrainingSessionStats? getSessionStats(TrainingSessionEntity? session) {
    return session?.statistics;
  }
}