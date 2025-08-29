import 'package:flutter/foundation.dart';
import '../entities/training_event_entity.dart';
import '../entities/event_based_training_timeline_entity.dart';
import 'event_based_compression_service.dart';

/// Enhanced decompression service for rich analytics from event-based compressed data
/// Provides high-level analysis functions for training session data
class EnhancedDecompressionService {
  
  /// Decompress and analyze training session data
  static Future<TrainingSessionAnalytics?> analyzeSession({
    required Uint8List? compressedData,
    required DateTime sessionStartTime,
    required String trainingMode,
  }) async {
    if (compressedData == null) return null;
    
    try {
      // Decompress using event-based compression service
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: compressedData,
        sessionStartTime: sessionStartTime,
      );
      
      if (timeline == null) {
        debugPrint('❌ [EnhancedDecompression] Failed to decompress timeline');
        return null;
      }
      
      // Analyze timeline for training insights
      return _analyzeTimeline(timeline, trainingMode);
    } catch (e) {
      debugPrint('❌ [EnhancedDecompression] Analysis failed: $e');
      return null;
    }
  }
  
  /// Extract force data only for basic analysis
  static Future<List<ForceDataPoint>?> extractForceData({
    required Uint8List? compressedData,
    required DateTime sessionStartTime,
  }) async {
    if (compressedData == null) return null;
    
    try {
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: compressedData,
        sessionStartTime: sessionStartTime,
      );
      
      if (timeline == null) return null;
      
      return timeline.timelinePoints.map((point) => ForceDataPoint(
        timestamp: point.timestamp,
        force: point.force,
        sampleIndex: point.sampleIndex,
      )).toList();
    } catch (e) {
      debugPrint('❌ [EnhancedDecompression] Force extraction failed: $e');
      return null;
    }
  }
  
  /// Extract events only for state analysis
  static Future<List<TrainingEventEntity>?> extractEvents({
    required Uint8List? compressedData,
    required DateTime sessionStartTime,
  }) async {
    if (compressedData == null) return null;
    
    try {
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: compressedData,
        sessionStartTime: sessionStartTime,
      );
      
      if (timeline == null) return null;
      
      final allEvents = <TrainingEventEntity>[];
      for (final point in timeline.timelinePoints) {
        allEvents.addAll(point.events);
      }
      
      return allEvents;
    } catch (e) {
      debugPrint('❌ [EnhancedDecompression] Event extraction failed: $e');
      return null;
    }
  }
  
  /// Analyze timeline and generate comprehensive training analytics
  static TrainingSessionAnalytics _analyzeTimeline(
    EventBasedTrainingTimeline timeline, 
    String trainingMode
  ) {
    // Extract all events for analysis
    final allEvents = <TrainingEventEntity>[];
    for (final point in timeline.timelinePoints) {
      allEvents.addAll(point.events);
    }
    
    // Analyze based on training mode
    switch (trainingMode.toLowerCase()) {
      case 'max_pull':
      case 'maxpull':
        return _analyzeMaxPullSession(timeline, allEvents);
      case 'endurance':
        return _analyzeEnduranceSession(timeline, allEvents);
      default:
        return _analyzeGeneralSession(timeline, allEvents);
    }
  }
  
  /// Analyze max pull training session
  static TrainingSessionAnalytics _analyzeMaxPullSession(
    EventBasedTrainingTimeline timeline,
    List<TrainingEventEntity> events,
  ) {
    final analytics = TrainingSessionAnalytics.base(
      sessionStartTime: timeline.sessionStartTime,
      sessionDuration: timeline.sessionDuration,
      totalSamples: timeline.totalSamples,
      totalEvents: timeline.totalEvents,
    );
    
    // Max pull specific analysis
    final pullAttempts = <PullAttempt>[];
    final handPerformance = <String, HandPerformanceStats>{};
    final restPeriods = <RestPeriod>[];
    
    // Track current attempt
    PullAttempt? currentAttempt;
    String currentHand = 'none';
    double maxForceInAttempt = 0.0;
    
    // Process timeline for pull attempts
    for (final point in timeline.timelinePoints) {
      // Update max force for current attempt
      if (currentAttempt != null && point.force > maxForceInAttempt) {
        maxForceInAttempt = point.force;
      }
      
      // Process events at this point
      for (final event in point.events) {
        switch (event.eventId) {
          case 4: // PULL_START
            currentAttempt = PullAttempt(
              startTime: event.timestamp,
              hand: currentHand,
              startForce: point.force,
            );
            maxForceInAttempt = point.force;
            break;
            
          case 10: // PULL_COMPLETE
          case 11: // PULL_FAILED
            if (currentAttempt != null) {
              final attempt = currentAttempt.copyWith(
                endTime: event.timestamp,
                endForce: point.force,
                maxForce: maxForceInAttempt,
                successful: event.eventId == 10,
                duration: event.timestamp.difference(currentAttempt.startTime),
              );
              pullAttempts.add(attempt);
              
              // Update hand performance
              _updateHandPerformance(handPerformance, attempt);
              currentAttempt = null;
            }
            break;
            
          case 8: // HAND_SWITCH
            if (event.payload != null) {
              currentHand = HandSelectionPayload.payloadToString(event.payload!);
            }
            break;
            
          case 102: // REST_DURATION
            if (event.payload != null) {
              restPeriods.add(RestPeriod(
                startTime: event.timestamp,
                duration: Duration(seconds: event.payload!),
                type: RestType.automatic,
              ));
            }
            break;
        }
      }
    }
    
    // Calculate session quality metrics
    final sessionQuality = _calculateMaxPullQuality(pullAttempts, timeline.sessionDuration);
    
    return analytics.copyWith(
      maxPullAnalytics: MaxPullAnalytics(
        totalAttempts: pullAttempts.length,
        successfulAttempts: pullAttempts.where((a) => a.successful).length,
        successRate: pullAttempts.isNotEmpty 
            ? pullAttempts.where((a) => a.successful).length / pullAttempts.length
            : 0.0,
        pullAttempts: pullAttempts,
        handPerformance: handPerformance,
        averageRestBetweenAttempts: _calculateAverageRest(restPeriods),
        peakForceAchieved: pullAttempts.isNotEmpty 
            ? pullAttempts.map((a) => a.maxForce).reduce((a, b) => a > b ? a : b)
            : 0.0,
      ),
      sessionQuality: sessionQuality,
      restAnalytics: RestAnalytics(
        totalRestPeriods: restPeriods.length,
        totalRestTime: restPeriods.fold(Duration.zero, (sum, rest) => sum + rest.duration),
        averageRestDuration: _calculateAverageRest(restPeriods),
        restPeriods: restPeriods,
      ),
    );
  }
  
  /// Analyze endurance training session
  static TrainingSessionAnalytics _analyzeEnduranceSession(
    EventBasedTrainingTimeline timeline,
    List<TrainingEventEntity> events,
  ) {
    final analytics = TrainingSessionAnalytics.base(
      sessionStartTime: timeline.sessionStartTime,
      sessionDuration: timeline.sessionDuration,
      totalSamples: timeline.totalSamples,
      totalEvents: timeline.totalEvents,
    );
    
    // Endurance specific analysis
    final sets = <EnduranceSet>[];
    final reps = <EnduranceRep>[];
    final restPeriods = <RestPeriod>[];
    
    // Track current set/rep
    EnduranceSet? currentSet;
    EnduranceRep? currentRep;
    
    // Process events for set/rep structure
    for (final event in events) {
      switch (event.eventId) {
        case 1: // SET_START
          currentSet = EnduranceSet(
            setNumber: sets.length + 1,
            startTime: event.timestamp,
            reps: const [],
          );
          break;
          
        case 5: // SET_COMPLETE
          if (currentSet != null) {
            sets.add(currentSet.copyWith(
              endTime: event.timestamp,
              duration: event.timestamp.difference(currentSet.startTime),
            ));
            currentSet = null;
          }
          break;
          
        case 2: // REP_START
          if (currentSet != null) {
            currentRep = EnduranceRep(
              repNumber: currentSet.reps.length + 1,
              startTime: event.timestamp,
            );
          }
          break;
          
        case 3: // REP_COMPLETE
        case 9: // REP_FAILED
          if (currentRep != null && currentSet != null) {
            final rep = currentRep.copyWith(
              endTime: event.timestamp,
              successful: event.eventId == 3,
              duration: event.timestamp.difference(currentRep.startTime),
            );
            reps.add(rep);
            currentSet = currentSet.copyWith(
              reps: [...currentSet.reps, rep],
            );
            currentRep = null;
          }
          break;
          
        case 102: // REST_DURATION
          if (event.payload != null) {
            restPeriods.add(RestPeriod(
              startTime: event.timestamp,
              duration: Duration(seconds: event.payload!),
              type: RestType.automatic,
            ));
          }
          break;
      }
    }
    
    // Calculate endurance metrics
    final totalReps = reps.length;
    final successfulReps = reps.where((r) => r.successful).length;
    final successRate = totalReps > 0 ? successfulReps / totalReps : 0.0;
    
    final sessionQuality = SessionQuality(
      dataQuality: timeline.totalSamples > 0 ? 0.95 : 0.0, // Assume high quality if we have data
      consistencyScore: _calculateConsistencyScore(reps),
      completionRate: sets.isNotEmpty ? 1.0 : 0.0, // Simplified
      interruptionCount: events.where((e) => e.eventId == 100).length, // SESSION_PAUSE events
    );
    
    return analytics.copyWith(
      enduranceAnalytics: EnduranceAnalytics(
        totalSets: sets.length,
        totalReps: totalReps,
        successfulReps: successfulReps,
        successRate: successRate,
        sets: sets,
        averageRepsPerSet: sets.isNotEmpty 
            ? sets.map((s) => s.reps.length).reduce((a, b) => a + b) / sets.length
            : 0.0,
        averageRepDuration: reps.isNotEmpty
            ? reps.map((r) => r.duration.inMilliseconds).reduce((a, b) => a + b) / reps.length / 1000
            : 0.0,
      ),
      sessionQuality: sessionQuality,
      restAnalytics: RestAnalytics(
        totalRestPeriods: restPeriods.length,
        totalRestTime: restPeriods.fold(Duration.zero, (sum, rest) => sum + rest.duration),
        averageRestDuration: _calculateAverageRest(restPeriods),
        restPeriods: restPeriods,
      ),
    );
  }
  
  /// Analyze general training session (fallback)
  static TrainingSessionAnalytics _analyzeGeneralSession(
    EventBasedTrainingTimeline timeline,
    List<TrainingEventEntity> events,
  ) {
    return TrainingSessionAnalytics.base(
      sessionStartTime: timeline.sessionStartTime,
      sessionDuration: timeline.sessionDuration,
      totalSamples: timeline.totalSamples,
      totalEvents: timeline.totalEvents,
    ).copyWith(
      sessionQuality: SessionQuality(
        dataQuality: timeline.totalSamples > 0 ? 0.9 : 0.0,
        consistencyScore: 0.8, // Default
        completionRate: 1.0, // Assume complete for general sessions
        interruptionCount: events.where((e) => e.eventId == 100).length,
      ),
    );
  }
  
  /// Update hand performance statistics
  static void _updateHandPerformance(
    Map<String, HandPerformanceStats> handPerformance,
    PullAttempt attempt,
  ) {
    final stats = handPerformance[attempt.hand] ?? HandPerformanceStats(
      hand: attempt.hand,
      attempts: 0,
      successfulAttempts: 0,
      maxForce: 0.0,
      averageForce: 0.0,
      totalForce: 0.0,
    );
    
    handPerformance[attempt.hand] = stats.copyWith(
      attempts: stats.attempts + 1,
      successfulAttempts: stats.successfulAttempts + (attempt.successful ? 1 : 0),
      maxForce: attempt.maxForce > stats.maxForce ? attempt.maxForce : stats.maxForce,
      totalForce: stats.totalForce + attempt.maxForce,
      averageForce: (stats.totalForce + attempt.maxForce) / (stats.attempts + 1),
    );
  }
  
  /// Calculate session quality for max pull sessions
  static SessionQuality _calculateMaxPullQuality(
    List<PullAttempt> attempts, 
    Duration sessionDuration,
  ) {
    if (attempts.isEmpty) {
      return const SessionQuality(
        dataQuality: 0.0,
        consistencyScore: 0.0,
        completionRate: 0.0,
        interruptionCount: 0,
      );
    }
    
    final successRate = attempts.where((a) => a.successful).length / attempts.length;
    final forceConsistency = _calculateForceConsistency(attempts);
    
    return SessionQuality(
      dataQuality: 0.95, // High quality assumed with event-based compression
      consistencyScore: forceConsistency,
      completionRate: successRate,
      interruptionCount: 0, // Would need to track from SESSION_PAUSE events
    );
  }
  
  /// Calculate force consistency across attempts
  static double _calculateForceConsistency(List<PullAttempt> attempts) {
    if (attempts.length < 2) return 1.0;
    
    final forces = attempts.map((a) => a.maxForce).toList();
    final mean = forces.reduce((a, b) => a + b) / forces.length;
    final variance = forces.map((f) => (f - mean) * (f - mean)).reduce((a, b) => a + b) / forces.length;
    final standardDeviation = variance > 0 ? (variance).abs().toDouble() : 0.0;
    final coefficientOfVariation = mean > 0 ? standardDeviation / mean : 0.0;
    
    // Convert to consistency score (lower CV = higher consistency)
    return (1.0 - coefficientOfVariation).clamp(0.0, 1.0);
  }
  
  /// Calculate consistency score for endurance reps
  static double _calculateConsistencyScore(List<EnduranceRep> reps) {
    if (reps.length < 2) return 1.0;
    
    final durations = reps.map((r) => r.duration.inMilliseconds).toList();
    final mean = durations.reduce((a, b) => a + b) / durations.length;
    final variance = durations.map((d) => (d - mean) * (d - mean)).reduce((a, b) => a + b) / durations.length;
    final standardDeviation = variance > 0 ? (variance).abs().toDouble() : 0.0;
    final coefficientOfVariation = mean > 0 ? standardDeviation / mean : 0.0;
    
    return (1.0 - coefficientOfVariation).clamp(0.0, 1.0);
  }
  
  /// Calculate average rest duration
  static Duration _calculateAverageRest(List<RestPeriod> restPeriods) {
    if (restPeriods.isEmpty) return Duration.zero;
    
    final totalMs = restPeriods
        .map((r) => r.duration.inMilliseconds)
        .reduce((a, b) => a + b);
    
    return Duration(milliseconds: totalMs ~/ restPeriods.length);
  }
}

// Analytics data structures
@immutable
class TrainingSessionAnalytics {
  final DateTime sessionStartTime;
  final Duration sessionDuration;
  final int totalSamples;
  final int totalEvents;
  final MaxPullAnalytics? maxPullAnalytics;
  final EnduranceAnalytics? enduranceAnalytics;
  final RestAnalytics? restAnalytics;
  final SessionQuality sessionQuality;
  
  const TrainingSessionAnalytics({
    required this.sessionStartTime,
    required this.sessionDuration,
    required this.totalSamples,
    required this.totalEvents,
    this.maxPullAnalytics,
    this.enduranceAnalytics,
    this.restAnalytics,
    required this.sessionQuality,
  });
  
  factory TrainingSessionAnalytics.base({
    required DateTime sessionStartTime,
    required Duration sessionDuration,
    required int totalSamples,
    required int totalEvents,
  }) {
    return TrainingSessionAnalytics(
      sessionStartTime: sessionStartTime,
      sessionDuration: sessionDuration,
      totalSamples: totalSamples,
      totalEvents: totalEvents,
      sessionQuality: const SessionQuality(
        dataQuality: 0.0,
        consistencyScore: 0.0,
        completionRate: 0.0,
        interruptionCount: 0,
      ),
    );
  }
  
  TrainingSessionAnalytics copyWith({
    DateTime? sessionStartTime,
    Duration? sessionDuration,
    int? totalSamples,
    int? totalEvents,
    MaxPullAnalytics? maxPullAnalytics,
    EnduranceAnalytics? enduranceAnalytics,
    RestAnalytics? restAnalytics,
    SessionQuality? sessionQuality,
  }) {
    return TrainingSessionAnalytics(
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      totalSamples: totalSamples ?? this.totalSamples,
      totalEvents: totalEvents ?? this.totalEvents,
      maxPullAnalytics: maxPullAnalytics ?? this.maxPullAnalytics,
      enduranceAnalytics: enduranceAnalytics ?? this.enduranceAnalytics,
      restAnalytics: restAnalytics ?? this.restAnalytics,
      sessionQuality: sessionQuality ?? this.sessionQuality,
    );
  }
}

@immutable
class MaxPullAnalytics {
  final int totalAttempts;
  final int successfulAttempts;
  final double successRate;
  final List<PullAttempt> pullAttempts;
  final Map<String, HandPerformanceStats> handPerformance;
  final Duration averageRestBetweenAttempts;
  final double peakForceAchieved;
  
  const MaxPullAnalytics({
    required this.totalAttempts,
    required this.successfulAttempts,
    required this.successRate,
    required this.pullAttempts,
    required this.handPerformance,
    required this.averageRestBetweenAttempts,
    required this.peakForceAchieved,
  });
}

@immutable
class EnduranceAnalytics {
  final int totalSets;
  final int totalReps;
  final int successfulReps;
  final double successRate;
  final List<EnduranceSet> sets;
  final double averageRepsPerSet;
  final double averageRepDuration;
  
  const EnduranceAnalytics({
    required this.totalSets,
    required this.totalReps,
    required this.successfulReps,
    required this.successRate,
    required this.sets,
    required this.averageRepsPerSet,
    required this.averageRepDuration,
  });
}

@immutable
class RestAnalytics {
  final int totalRestPeriods;
  final Duration totalRestTime;
  final Duration averageRestDuration;
  final List<RestPeriod> restPeriods;
  
  const RestAnalytics({
    required this.totalRestPeriods,
    required this.totalRestTime,
    required this.averageRestDuration,
    required this.restPeriods,
  });
}

@immutable
class SessionQuality {
  final double dataQuality; // 0.0 to 1.0
  final double consistencyScore; // 0.0 to 1.0
  final double completionRate; // 0.0 to 1.0
  final int interruptionCount;
  
  const SessionQuality({
    required this.dataQuality,
    required this.consistencyScore,
    required this.completionRate,
    required this.interruptionCount,
  });
}

@immutable
class PullAttempt {
  final DateTime startTime;
  final DateTime? endTime;
  final String hand;
  final double startForce;
  final double? endForce;
  final double maxForce;
  final bool successful;
  final Duration duration;
  
  const PullAttempt({
    required this.startTime,
    this.endTime,
    required this.hand,
    required this.startForce,
    this.endForce,
    this.maxForce = 0.0,
    this.successful = false,
    this.duration = Duration.zero,
  });
  
  PullAttempt copyWith({
    DateTime? startTime,
    DateTime? endTime,
    String? hand,
    double? startForce,
    double? endForce,
    double? maxForce,
    bool? successful,
    Duration? duration,
  }) {
    return PullAttempt(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hand: hand ?? this.hand,
      startForce: startForce ?? this.startForce,
      endForce: endForce ?? this.endForce,
      maxForce: maxForce ?? this.maxForce,
      successful: successful ?? this.successful,
      duration: duration ?? this.duration,
    );
  }
}

@immutable
class EnduranceSet {
  final int setNumber;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration duration;
  final List<EnduranceRep> reps;
  
  const EnduranceSet({
    required this.setNumber,
    required this.startTime,
    this.endTime,
    this.duration = Duration.zero,
    required this.reps,
  });
  
  EnduranceSet copyWith({
    int? setNumber,
    DateTime? startTime,
    DateTime? endTime,
    Duration? duration,
    List<EnduranceRep>? reps,
  }) {
    return EnduranceSet(
      setNumber: setNumber ?? this.setNumber,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      reps: reps ?? this.reps,
    );
  }
}

@immutable
class EnduranceRep {
  final int repNumber;
  final DateTime startTime;
  final DateTime? endTime;
  final bool successful;
  final Duration duration;
  
  const EnduranceRep({
    required this.repNumber,
    required this.startTime,
    this.endTime,
    this.successful = false,
    this.duration = Duration.zero,
  });
  
  EnduranceRep copyWith({
    int? repNumber,
    DateTime? startTime,
    DateTime? endTime,
    bool? successful,
    Duration? duration,
  }) {
    return EnduranceRep(
      repNumber: repNumber ?? this.repNumber,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      successful: successful ?? this.successful,
      duration: duration ?? this.duration,
    );
  }
}

@immutable
class HandPerformanceStats {
  final String hand;
  final int attempts;
  final int successfulAttempts;
  final double maxForce;
  final double averageForce;
  final double totalForce;
  
  const HandPerformanceStats({
    required this.hand,
    required this.attempts,
    required this.successfulAttempts,
    required this.maxForce,
    required this.averageForce,
    required this.totalForce,
  });
  
  HandPerformanceStats copyWith({
    String? hand,
    int? attempts,
    int? successfulAttempts,
    double? maxForce,
    double? averageForce,
    double? totalForce,
  }) {
    return HandPerformanceStats(
      hand: hand ?? this.hand,
      attempts: attempts ?? this.attempts,
      successfulAttempts: successfulAttempts ?? this.successfulAttempts,
      maxForce: maxForce ?? this.maxForce,
      averageForce: averageForce ?? this.averageForce,
      totalForce: totalForce ?? this.totalForce,
    );
  }
  
  double get successRate => attempts > 0 ? successfulAttempts / attempts : 0.0;
}

@immutable
class RestPeriod {
  final DateTime startTime;
  final Duration duration;
  final RestType type;
  
  const RestPeriod({
    required this.startTime,
    required this.duration,
    required this.type,
  });
}

@immutable
class ForceDataPoint {
  final DateTime timestamp;
  final double force;
  final int sampleIndex;
  
  const ForceDataPoint({
    required this.timestamp,
    required this.force,
    required this.sampleIndex,
  });
}

enum RestType {
  manual,
  automatic,
  systemPause,
}