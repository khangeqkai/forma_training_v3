import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';
import '../../../device/domain/entities/training_session_entity.dart';

part 'endurance_rep_breakdown_entity_minimal.freezed.dart';

/// Minimal individual rep breakdown entity for granular endurance analysis
/// 
/// This entity follows a minimal design philosophy:
/// - Only stores essential identification and core data
/// - All metrics, durations, events are derived from compressed_temporal_data
/// - Session-level metadata is retrieved from parent endurance_sessions table
/// - Eliminates data duplication and reduces storage overhead
@freezed
class EnduranceRepBreakdownEntityMinimal with _$EnduranceRepBreakdownEntityMinimal {
  const factory EnduranceRepBreakdownEntityMinimal({
    // Primary identification
    required String id,                       // Simple UUID (no business logic)
    required String userId,                   // User ID for PowerSync user-level sync
    required String enduranceSessionId,      // FK to parent endurance_sessions table
    
    // Rep classification (minimal metadata for queries)
    required HandSelection hand,             // Left/Right/None hand selection
    required int setNumber,                  // Set number (1, 2, 3...)
    required int repInSetNumber,            // Rep number within the set (1, 2, 3...)
    
    // Core data storage
    required Uint8List compressedTemporalData, // Compressed force+event data for this rep
    
    // Audit fields
    required DateTime createdAt,             // Record creation timestamp
    required DateTime updatedAt,             // Last modification timestamp
  }) = _EnduranceRepBreakdownEntityMinimal;
}

/// Extension methods for data derivation
extension EnduranceRepBreakdownEntityMinimalX on EnduranceRepBreakdownEntityMinimal {
  
  /// Derive all metrics from compressed temporal data
  /// This would decompress and analyze the temporal data to extract:
  /// - Force statistics (max, avg, std dev)
  /// - Duration metrics (total duration, work time)
  /// - Event analysis (rep outcome, event count)
  /// - Timeline data (start/end timestamps)
  Future<Map<String, dynamic>> deriveMetrics() async {
    // TODO: Implement temporal data decompression and analysis
    // This would use the same decompression service to extract all metrics
    throw UnimplementedError('Metrics derivation from compressed data not yet implemented');
  }
  
  /// Get rep outcome by analyzing events in compressed data
  Future<String> getRepOutcome() async {
    // TODO: Decompress and analyze events to determine success/failure/skip
    throw UnimplementedError('Rep outcome analysis not yet implemented');
  }
  
  /// Get rep duration by analyzing temporal data
  Future<int> getRepDurationMs() async {
    // TODO: Decompress and calculate actual rep duration
    throw UnimplementedError('Duration analysis not yet implemented');
  }
  
  /// Get force statistics by analyzing force samples
  Future<Map<String, double>> getForceStats() async {
    // TODO: Decompress and calculate max, avg, std dev of force data
    throw UnimplementedError('Force analysis not yet implemented');
  }
}