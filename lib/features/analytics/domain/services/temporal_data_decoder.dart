import 'dart:typed_data';
import '../models/temporal_force_data.dart';
import '../../../train/data/services/dual_stream_compression_service.dart';
import '../../../device/domain/entities/training_session_entity.dart' as training;

/// Service for decoding temporal data blob from max pull sessions
class TemporalDataDecoder {
  /// Decode temporal data blob into structured force measurements
  static Future<List<TemporalForceData>> decode(Uint8List temporalDataBlob) async {
    try {
      // Use new dual-stream decompression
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
  
  
  /// Get summary statistics from temporal data
  static TemporalDataSummary getSummary(List<TemporalForceData> data) {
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
    
    return TemporalDataSummary(
      totalDataPoints: data.length,
      leftDataPoints: leftData.length,
      rightDataPoints: rightData.length,
      maxLeft: maxLeft,
      maxRight: maxRight,
      avgLeft: avgLeft,
      avgRight: avgRight,
      durationMs: totalDuration,
    );
  }
}

enum HandSelection {
  left,
  right,
}