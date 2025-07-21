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
  
}