import 'package:flutter/foundation.dart';
import '../models/temporal_force_data.dart';
import '../../../train/domain/services/rle_delta_compression_service.dart';
import '../../../device/domain/entities/training_session_entity.dart' as training;

/// Enhanced service for decoding temporal data with event-based rest period analysis
class TemporalDataDecoder {
  
  /// Decode temporal data blob using RLE+Delta compression format
  static Future<List<TemporalForceData>> decode(Uint8List temporalDataBlob) async {
    try {
      debugPrint('📊 [TemporalDecoder] Decoding RLE+Delta temporal data...');
      
      final rleSamples = await RleDeltaCompressionService.decompress(
        compressedData: temporalDataBlob,
      );
      
      if (rleSamples == null || rleSamples.isEmpty) {
        debugPrint('⚠️ [TemporalDecoder] No samples returned from decompression');
        return [];
      }
      
      debugPrint('✅ [TemporalDecoder] Decoded ${rleSamples.length} samples');
      
      final forceData = <TemporalForceData>[];
      
      // Convert RLE samples to TemporalForceData
      for (final (timestampMs, forceKg, hand) in rleSamples) {
        forceData.add(TemporalForceData(
          timestampMs: timestampMs,
          hand: _convertHandSelection(hand),
          force: forceKg,
        ));
      }
      
      final leftCount = forceData.where((d) => d.hand == HandSelection.left && d.force > 0).length;
      final rightCount = forceData.where((d) => d.hand == HandSelection.right && d.force > 0).length;
      final zeroCount = forceData.where((d) => d.force == 0).length;
      debugPrint('📊 [TemporalDecoder] Processed ${forceData.length} points: $leftCount left, $rightCount right, $zeroCount zeros');
      
      return forceData;
    } catch (e) {
      throw Exception('Failed to decode RLE+Delta temporal data: $e');
    }
  }
  
  /// Extract rest periods from RLE+Delta compressed timeline data
  static Future<List<RestPeriodData>> extractRestPeriods(
    Uint8List temporalDataBlob,
    DateTime sessionStart,
  ) async {
    try {
      debugPrint('🔍 [TemporalDecoder] Extracting rest periods from RLE+Delta format...');
      final rleSamples = await RleDeltaCompressionService.decompress(
        compressedData: temporalDataBlob,
      );
      
      if (rleSamples == null || rleSamples.isEmpty) {
        debugPrint('⚠️ [TemporalDecoder] No samples returned from RLE+Delta decompression');
        return [];
      }
      
      // Extract rest periods from zero sequences in the data
      final restPeriods = <RestPeriodData>[];
      DateTime? restStartTime;
      
      for (int i = 0; i < rleSamples.length; i++) {
        final (timestampMs, forceKg, _) = rleSamples[i];
        final currentTime = sessionStart.add(Duration(milliseconds: timestampMs.round()));
        
        if (forceKg == 0.0) {
          // Start of rest period
          restStartTime ??= currentTime;
        } else {
          // End of rest period
          if (restStartTime != null) {
            final durationSeconds = currentTime.difference(restStartTime).inSeconds;
            if (durationSeconds > 0) {
              restPeriods.add(RestPeriodData(
                durationSeconds: durationSeconds,
                startTime: restStartTime,
                endTime: currentTime,
              ));
              debugPrint('⏱️ [TemporalDecoder] Rest period: ${durationSeconds}s');
            }
            restStartTime = null;
          }
        }
      }
      
      // Handle trailing rest period
      if (restStartTime != null) {
        final lastSample = rleSamples.last;
        final endTime = sessionStart.add(Duration(milliseconds: lastSample.$1.round()));
        final durationSeconds = endTime.difference(restStartTime).inSeconds;
        if (durationSeconds > 0) {
          restPeriods.add(RestPeriodData(
            durationSeconds: durationSeconds,
            startTime: restStartTime,
            endTime: endTime,
          ));
        }
      }
      
      debugPrint('📊 [TemporalDecoder] Extracted ${restPeriods.length} rest periods from RLE+Delta format');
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
      case training.HandSelection.none:
        // For rest periods (force = 0), default to left since analytics enum has no 'none'
        // The actual hand doesn't matter when force is 0
        return HandSelection.left;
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

