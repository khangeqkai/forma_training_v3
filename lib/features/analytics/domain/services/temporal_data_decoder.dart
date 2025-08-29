import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';
import '../../../train/domain/services/event_based_compression_service.dart';
import '../../../device/domain/entities/training_session_entity.dart' as training;

/// Enhanced service for decoding temporal data with event-based rest period analysis
class TemporalDataDecoder {
  
  /// Decode temporal data blob into structured force measurements
  static Future<List<TemporalForceData>> decode(Uint8List temporalDataBlob) async {
    try {
      // Use event-based decompression with rich timeline support
      final sessionStart = DateTime.now(); // We only need relative timestamps
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: temporalDataBlob, 
        sessionStartTime: sessionStart
      );
      
      if (timeline == null || timeline.timelinePoints.isEmpty) {
        return [];
      }
      
      final forceData = <TemporalForceData>[];
      
      debugPrint('📊 [TemporalDecoder] Decoding ${timeline.timelinePoints.length} timeline points');
      
      // Extract force data from timeline points with persistent hand tracking
      training.HandSelection currentHand = training.HandSelection.right; // Default starting hand
      
      for (final point in timeline.timelinePoints) {
        // Check for hand switch events at this point
        for (final event in point.events) {
          if (event.eventId == 8 && event.payload != null) { // HAND_SWITCH event
            final newHand = event.payload == 0 ? training.HandSelection.left : 
                           event.payload == 1 ? training.HandSelection.right : 
                           training.HandSelection.none;
            if (newHand != currentHand) {
              debugPrint('🔄 [TemporalDecoder] Hand switch detected: ${currentHand.name} → ${newHand.name}');
              currentHand = newHand;
            }
          }
        }
        
        // Skip data points without valid hand selection
        if (currentHand == training.HandSelection.none) {
          continue;
        }
        
        // Convert to milliseconds relative to start
        final timestampMs = point.timestamp.difference(sessionStart).inMilliseconds.toDouble();
        
        forceData.add(TemporalForceData(
          timestampMs: timestampMs,
          hand: _convertHandSelection(currentHand),
          force: point.force,
        ));
      }
      
      final leftCount = forceData.where((d) => d.hand == HandSelection.left).length;
      final rightCount = forceData.where((d) => d.hand == HandSelection.right).length;
      debugPrint('📊 [TemporalDecoder] Extracted ${forceData.length} data points: $leftCount left, $rightCount right');
      
      return forceData;
    } catch (e) {
      throw Exception('Failed to decode temporal data: $e');
    }
  }
  
  /// Extract rest periods from event-based decompressed timeline  
  static Future<List<RestPeriodData>> extractRestPeriods(
    Uint8List temporalDataBlob,
    DateTime sessionStart,
  ) async {
    try {
      // Get event-based timeline with rich event context
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: temporalDataBlob,
        sessionStartTime: sessionStart,
      );
      
      if (timeline == null || timeline.timelinePoints.isEmpty) {
        return [];
      }
      
      final restPeriods = <RestPeriodData>[];
      DateTime? restStartTime;
      
      debugPrint('🔍 [TemporalDecoder] Extracting rest periods from ${timeline.timelinePoints.length} timeline points');
      
      // Parse through timeline points looking for rest events
      for (final point in timeline.timelinePoints) {
        for (final event in point.events) {
          // REST_START event (ID: 6)
          if (event.eventId == 6) {
            restStartTime = point.timestamp;
            debugPrint('⏸️ [TemporalDecoder] REST_START detected at ${point.timestamp}');
          }
          // REST_END event (ID: 7) 
          else if (event.eventId == 7 && restStartTime != null) {
            final durationSeconds = point.timestamp.difference(restStartTime).inSeconds;
            
            restPeriods.add(RestPeriodData(
              durationSeconds: durationSeconds,
              startTime: restStartTime,
              endTime: point.timestamp,
            ));
            
            debugPrint('▶️ [TemporalDecoder] REST_END detected, duration: ${durationSeconds}s');
            restStartTime = null; // Reset for next rest period
          }
          // REST_DURATION event (ID: 102 with payload) - MAX PULL MODE
          else if (event.eventId == 102 && event.payload != null) {
            final durationSeconds = event.payload!;
            // For max pull mode, REST_DURATION represents time when force was below threshold
            // The rest period starts when we transition from pulling to below-threshold
            final restEnd = point.timestamp; // This is when we returned to pulling
            final restStart = restEnd.subtract(Duration(seconds: durationSeconds));
            
            restPeriods.add(RestPeriodData(
              durationSeconds: durationSeconds,
              startTime: restStart,
              endTime: restEnd,
            ));
            
            debugPrint('⏱️ [TemporalDecoder] REST_DURATION (max pull): ${durationSeconds}s ending at $restEnd');
          }
        }
      }
      
      debugPrint('📊 [TemporalDecoder] Extracted ${restPeriods.length} rest periods');
      return restPeriods;
    } catch (e) {
      debugPrint('❌ [TemporalDecoder] Failed to extract rest periods: $e');
      return []; // Return empty list if extraction fails
    }
  }
  
  /// Convert training entity HandSelection to analytics HandSelection
  static HandSelection _convertHandSelection(
    training.HandSelection trainingHandSelection
  ) {
    switch (trainingHandSelection) {
      case training.HandSelection.left:
        return HandSelection.left;
      case training.HandSelection.right:
        return HandSelection.right;
      default:
        return HandSelection.right; // Default fallback
    }
  }
  
  
  /// Get enhanced summary statistics with rest period analysis
  static Future<TemporalDataSummary> getSummary(
    List<TemporalForceData> data,
    Uint8List? temporalDataBlob,
    DateTime sessionStart,
  ) async {
    if (data.isEmpty) {
      return TemporalDataSummary.empty();
    }
    
    final leftData = data.where((d) => d.hand == HandSelection.left);
    final rightData = data.where((d) => d.hand == HandSelection.right);
    
    double? maxLeft = leftData.isNotEmpty 
        ? leftData.map((d) => d.force).reduce((a, b) => a > b ? a : b)
        : null;
        
    double? maxRight = rightData.isNotEmpty 
        ? rightData.map((d) => d.force).reduce((a, b) => a > b ? a : b)
        : null;
        
    double? avgLeft = leftData.isNotEmpty 
        ? leftData.map((d) => d.force).reduce((a, b) => a + b) / leftData.length
        : null;
        
    double? avgRight = rightData.isNotEmpty 
        ? rightData.map((d) => d.force).reduce((a, b) => a + b) / rightData.length
        : null;
    
    final totalDuration = data.isNotEmpty ? data.last.timestampMs : 0.0;
    
    // Extract rest period data if available
    List<RestPeriodData> restPeriods = [];
    int totalRestSeconds = 0;
    int effortPeriods = 0;
    
    if (temporalDataBlob != null) {
      try {
        restPeriods = await extractRestPeriods(temporalDataBlob, sessionStart);
        totalRestSeconds = restPeriods.fold(0, (sum, rest) => sum + rest.durationSeconds);
        effortPeriods = restPeriods.length + 1; // Rest periods + 1 = effort periods
      } catch (e) {
        // If rest period extraction fails, continue with basic summary
      }
    }
    
    return TemporalDataSummary(
      totalDataPoints: data.length,
      leftDataPoints: leftData.length,
      rightDataPoints: rightData.length,
      maxLeft: maxLeft,
      maxRight: maxRight,
      avgLeft: avgLeft,
      avgRight: avgRight,
      durationMs: totalDuration,
      restPeriods: restPeriods,
      totalRestSeconds: totalRestSeconds,
      effortPeriods: effortPeriods,
    );
  }
}

enum HandSelection {
  left,
  right,
}