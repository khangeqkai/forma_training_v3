import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../entities/training_event_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../data/services/optimized_endurance_compression_service.dart';
import '../entities/endurance_rep_breakdown_entity_minimal.dart';

/// Service for breaking down endurance sessions into individual compressed reps
/// 
/// This service analyzes temporal data and events to:
/// 1. Identify rep boundaries (start → end events)  
/// 2. Extract force data for each rep
/// 3. Compress each rep individually
/// 4. Create EnduranceRepBreakdownEntity records
class EnduranceRepBreakdownService {
  
  /// Break down session temporal data into individual compressed reps
  /// 
  /// Returns list of rep breakdown entities ready for database storage
  static Future<List<EnduranceRepBreakdownEntityMinimal>> breakdownSession({
    required String sessionId,
    required String userId,
    required List<(double, HandSelection)> forceData,
    required List<TrainingEventEntity> events,
    required Map<String, dynamic> perRepData,
  }) async {
    debugPrint('🔄 [RepBreakdown] Starting breakdown for session: $sessionId');
    debugPrint('  - Force data points: ${forceData.length}');
    debugPrint('  - Training events: ${events.length}');
    
    if (forceData.isEmpty || events.isEmpty) {
      debugPrint('❌ [RepBreakdown] No data to process');
      return [];
    }
    
    // Step 1: Identify rep boundaries from events
    final repBoundaries = _identifyRepBoundaries(events, forceData.length);
    debugPrint('📊 [RepBreakdown] Found ${repBoundaries.length} rep boundaries');
    
    // Step 2: Extract per-rep metadata from existing perRepData
    final repMetadata = _extractRepMetadata(perRepData);
    debugPrint('📊 [RepBreakdown] Extracted metadata for ${repMetadata.length} reps');
    
    // Step 3: Process each rep chunk
    List<EnduranceRepBreakdownEntityMinimal> breakdownEntities = [];
    int skippedEmptyReps = 0;
    
    for (int i = 0; i < repBoundaries.length; i++) {
      final boundary = repBoundaries[i];
      final metadata = i < repMetadata.length ? repMetadata[i] : null;
      
      // Use hand from metadata if available, otherwise keep boundary's default
      final repHand = metadata?.hand ?? boundary.hand;
      
      debugPrint('🔄 [RepBreakdown] Processing rep ${i + 1}/${repBoundaries.length}');
      debugPrint('  - Sample range: ${boundary.startSampleIndex} → ${boundary.endSampleIndex}');
      debugPrint('  - Ending type: ${boundary.endingType}');
      debugPrint('  - Hand: ${repHand.name}');
      
      // Extract force data for this rep
      // Note: sublist end index is exclusive, so we add 1, but clamp to list length
      final repForceData = forceData.sublist(
        boundary.startSampleIndex,
        (boundary.endSampleIndex + 1).clamp(boundary.startSampleIndex, forceData.length),
      );
      
      // Check if this rep has any meaningful force data (above 5kg threshold)
      final hasMeaningfulForce = repForceData.any((sample) => sample.$1 >= 5.0);
      
      if (!hasMeaningfulForce) {
        // Get max force for debugging
        final maxForce = repForceData.isNotEmpty 
            ? repForceData.map((s) => s.$1).reduce((a, b) => a > b ? a : b)
            : 0.0;
        debugPrint('⚠️ [RepBreakdown] Rep ${i + 1} has no meaningful force (max: ${maxForce.toStringAsFixed(1)}kg < 5kg) - skipping save');
        skippedEmptyReps++;
        continue; // Skip this rep, don't save it to database
      }
      
      // Extract events for this rep  
      final originalRepEvents = events.where((event) =>
        event.sampleIndex >= boundary.startSampleIndex && 
        event.sampleIndex <= boundary.endSampleIndex
      ).toList();
      
      // NORMALIZE: Adjust events to be relative to rep start (sample index 0, timestamp 0)
      final repEvents = originalRepEvents.map((event) {
        return TrainingEventEntity(
          eventId: event.eventId,
          sampleIndex: event.sampleIndex - boundary.startSampleIndex, // Make relative to rep start
          timestamp: DateTime.fromMillisecondsSinceEpoch(
            event.timestamp.millisecondsSinceEpoch - 
            boundary.startTimestamp.millisecondsSinceEpoch
          ), // Make timestamp relative to rep start
        );
      }).toList();
      
      debugPrint('🔄 [RepBreakdown] Normalized ${repEvents.length} events for rep ${i + 1}');
      if (repEvents.isNotEmpty) {
        debugPrint('  - First event: sample ${repEvents.first.sampleIndex} (was ${originalRepEvents.first.sampleIndex})');
        debugPrint('  - Last event: sample ${repEvents.last.sampleIndex} (was ${originalRepEvents.last.sampleIndex})');
      }
      
      // Compress rep data with normalized timestamps/samples
      final compressedData = await _compressRepData(repForceData, repEvents);
      
      if (compressedData != null) {
        // Create minimal breakdown entity (only essential data)
        final entity = EnduranceRepBreakdownEntityMinimal(
          id: const Uuid().v4(), // Generate clean UUID (no business logic)
          userId: userId,
          enduranceSessionId: sessionId, // Clean foreign key reference
          hand: repHand, // Use hand from metadata (which comes from perRepData)
          setNumber: metadata?.setNumber ?? 1,
          repInSetNumber: metadata?.repInSetNumber ?? (i + 1),
          compressedTemporalData: compressedData, // All other data stored here
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        breakdownEntities.add(entity);
        
        debugPrint('✅ [RepBreakdown] Rep ${i + 1} processed: ${compressedData.length} bytes compressed');
      } else {
        debugPrint('❌ [RepBreakdown] Failed to compress rep ${i + 1}');
      }
    }
    
    debugPrint('🎯 [RepBreakdown] Breakdown complete: ${breakdownEntities.length} reps saved, $skippedEmptyReps empty reps skipped');
    
    if (skippedEmptyReps > 0) {
      debugPrint('📊 [RepBreakdown] Filtered out $skippedEmptyReps reps with no meaningful force data (< 5kg)');
    }
    
    return breakdownEntities;
  }
  
  /// Identify rep boundaries from training events
  static List<RepBoundary> _identifyRepBoundaries(
    List<TrainingEventEntity> events,
    int totalSamples,
  ) {
    List<RepBoundary> boundaries = [];
    RepBoundary? currentRep;
    
    for (final event in events) {
      switch (event.eventId) {
        case 12: // ENDURANCE_REP_START
          // Start new rep
          if (currentRep != null) {
            // Previous rep didn't have proper ending - mark as session end
            final endBoundary = currentRep.copyWith(
              endSampleIndex: event.sampleIndex - 1,
              endingType: RepEndingType.sessionEndMidRep,
              durationMs: _calculateDuration(currentRep.startTimestamp, event.timestamp),
            );
            boundaries.add(endBoundary);
          }
          
          currentRep = RepBoundary(
            startSampleIndex: event.sampleIndex,
            endSampleIndex: totalSamples - 1, // Placeholder
            startTimestamp: event.timestamp,
            endTimestamp: null,
            hand: HandSelection.none, // Will be determined from data
            endingType: RepEndingType.sessionEndMidRep, // Default
            durationMs: 0,
          );
          break;
          
        case 13: // ENDURANCE_REP_SUCCESS
        case 14: // ENDURANCE_REP_FAILED  
        case 15: // ENDURANCE_REP_SKIP
          if (currentRep != null) {
            final endingType = event.eventId == 13 
                ? RepEndingType.success
                : event.eventId == 14
                    ? RepEndingType.failed
                    : RepEndingType.skip;
                    
            final completedRep = currentRep.copyWith(
              endSampleIndex: event.sampleIndex,
              endTimestamp: event.timestamp,
              endingType: endingType,
              durationMs: _calculateDuration(currentRep.startTimestamp, event.timestamp),
            );
            
            boundaries.add(completedRep);
            currentRep = null;
          }
          break;
      }
    }
    
    // Handle case where session ended mid-rep
    if (currentRep != null) {
      final finalRep = currentRep.copyWith(
        endSampleIndex: totalSamples - 1,
        endingType: RepEndingType.sessionEndMidRep,
        endTimestamp: DateTime.now(),
        durationMs: 0, // Unknown duration
      );
      boundaries.add(finalRep);
    }
    
    // Note: Hand will be extracted from perRepData metadata, not determined from force patterns
    
    return boundaries;
  }
  
  /// Extract rep metadata from existing perRepData structure
  static List<RepMetadata> _extractRepMetadata(Map<String, dynamic> perRepData) {
    List<RepMetadata> metadata = [];
    
    if (perRepData.containsKey('reps')) {
      final reps = (perRepData['reps'] as List<dynamic>).cast<Map<String, dynamic>>();
      
      for (final rep in reps) {
        // Extract hand from perRepData (stored as 'left' or 'right' string)
        final handString = rep['hand'] as String?;
        final hand = handString == 'left' 
            ? HandSelection.left 
            : handString == 'right' 
                ? HandSelection.right 
                : HandSelection.none;
        
        metadata.add(RepMetadata(
          setNumber: rep['set_number'] ?? 1,
          repInSetNumber: rep['rep_number'] ?? 1,
          hand: hand,
          startTime: DateTime.tryParse(rep['start_time'] ?? ''),
          endTime: DateTime.tryParse(rep['end_time'] ?? ''),
          workTimeMs: ((rep['work_time_seconds'] ?? 0.0) * 1000).round(),
        ));
      }
    }
    
    return metadata;
  }
  
  /// Compress individual rep data using optimized endurance compression
  static Future<Uint8List?> _compressRepData(
    List<(double, HandSelection)> forceData,
    List<TrainingEventEntity> events,
  ) async {
    try {
      return await OptimizedEnduranceCompressionService.compress(
        forceData: forceData,
        events: events,
      );
    } catch (e) {
      debugPrint('❌ [RepBreakdown] Compression failed: $e');
      return null;
    }
  }
  
  /// Calculate duration between timestamps
  static int _calculateDuration(DateTime start, DateTime end) {
    return end.difference(start).inMilliseconds;
  }
}

/// Rep boundary information
@immutable
class RepBoundary {
  final int startSampleIndex;
  final int endSampleIndex;
  final DateTime startTimestamp;
  final DateTime? endTimestamp;
  final HandSelection hand;
  final RepEndingType endingType;
  final int durationMs;
  
  const RepBoundary({
    required this.startSampleIndex,
    required this.endSampleIndex,
    required this.startTimestamp,
    required this.endTimestamp,
    required this.hand,
    required this.endingType,
    required this.durationMs,
  });
  
  RepBoundary copyWith({
    int? startSampleIndex,
    int? endSampleIndex,
    DateTime? startTimestamp,
    DateTime? endTimestamp,
    HandSelection? hand,
    RepEndingType? endingType,
    int? durationMs,
  }) {
    return RepBoundary(
      startSampleIndex: startSampleIndex ?? this.startSampleIndex,
      endSampleIndex: endSampleIndex ?? this.endSampleIndex,
      startTimestamp: startTimestamp ?? this.startTimestamp,
      endTimestamp: endTimestamp ?? this.endTimestamp,
      hand: hand ?? this.hand,
      endingType: endingType ?? this.endingType,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

/// Rep metadata extracted from perRepData
@immutable
class RepMetadata {
  final int setNumber;
  final int repInSetNumber;
  final HandSelection hand;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? workTimeMs;
  
  const RepMetadata({
    required this.setNumber,
    required this.repInSetNumber,
    required this.hand,
    required this.startTime,
    required this.endTime,
    required this.workTimeMs,
  });
}

/// Rep ending types
enum RepEndingType {
  success,           // Normal completion (ENDURANCE_REP_SUCCESS)
  failed,            // Rep failed (ENDURANCE_REP_FAILED)
  skip,              // User skipped (ENDURANCE_REP_SKIP)
  restSkip,          // Rest skipped (ENDURANCE_REP_REST_SKIP)
  setRestSkip,       // Set rest skipped (ENDURANCE_SET_REST_SKIP)
  sessionEndMidRep,  // Session ended during rep
}