import 'dart:typed_data';
import '../models/temporal_force_data.dart';
import '../../../train/data/services/dual_stream_compression_service.dart';
import '../../../device/domain/entities/training_session_entity.dart' as training;

/// Enhanced service for decoding temporal data with rest period analysis
class TemporalDataDecoder {
  static const double _restMarkerValue = -127.0;
  
  /// Decode temporal data blob into structured force measurements
  static Future<List<TemporalForceData>> decode(Uint8List temporalDataBlob) async {
    try {
      // Use enhanced dual-stream decompression with rest period support
      final sessionStart = DateTime.now(); // We only need relative timestamps
      final decompressedData = await DualStreamCompressionService.decompress(
        temporalDataBlob, 
        sessionStart
      );
      
      final forceData = <TemporalForceData>[];
      
      for (int i = 0; i < decompressedData.length; i++) {
        final (timestamp, hand, force) = decompressedData[i];
        
        // Convert to milliseconds relative to start
        final timestampMs = timestamp.difference(sessionStart).inMilliseconds.toDouble();
        
        forceData.add(TemporalForceData(
          timestampMs: timestampMs,
          hand: _convertHandSelection(hand),
          force: force,
        ));
      }
      
      return forceData;
    } catch (e) {
      throw Exception('Failed to decode temporal data: $e');
    }
  }
  
  /// Extract rest periods from raw decompressed data  
  static Future<List<RestPeriodData>> extractRestPeriods(
    Uint8List temporalDataBlob,
    DateTime sessionStart,
  ) async {
    try {
      // Get raw compressed data before force-only filtering  
      final decompressedData = await DualStreamCompressionService.decompress(
        temporalDataBlob,
        sessionStart,
      );
      
      final restPeriods = <RestPeriodData>[];
      
      // Parse through data looking for rest period patterns
      for (int i = 0; i < decompressedData.length; i++) {
        final (timestamp, _, force) = decompressedData[i];
        
        // Look for rest marker pattern: -127, duration, -127
        if (force == _restMarkerValue && i + 2 < decompressedData.length) {
          final nextForce = decompressedData[i + 1].$3;
          final endMarkerForce = decompressedData[i + 2].$3;
          
          if (endMarkerForce == _restMarkerValue) {
            // Found valid rest period
            final durationSeconds = nextForce.toInt();
            final restStart = timestamp;
            final restEnd = timestamp.add(Duration(seconds: durationSeconds));
            
            restPeriods.add(RestPeriodData(
              durationSeconds: durationSeconds,
              startTime: restStart,
              endTime: restEnd,
            ));
            
            // Skip the duration and end marker
            i += 2;
          }
        }
      }
      
      return restPeriods;
    } catch (e) {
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