import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';
import '../../../device/domain/entities/training_session_entity.dart';
import '../services/endurance_rep_breakdown_service.dart';

part 'endurance_rep_breakdown_entity.freezed.dart';

/// Individual rep breakdown entity for granular endurance analysis
/// 
/// Each entity represents one complete rep from start to end, with:
/// - Compressed temporal data for that specific rep
/// - Rep-specific metrics and metadata
/// - Outcome tracking (success/failed/skipped)
/// - References back to parent endurance session
@freezed
class EnduranceRepBreakdownEntity with _$EnduranceRepBreakdownEntity {
  const factory EnduranceRepBreakdownEntity({
    required String id,                       // Unique rep ID: {sessionId}_rep_{sequenceNumber}
    required String userId,                   // User ID for PowerSync sync
    required String enduranceSessionId,      // Parent session reference
    required int repSequenceNumber,          // Rep number in entire session (1, 2, 3...)
    required HandSelection hand,             // Left/Right/Both hand selection
    required int setNumber,                  // Set number (1, 2, 3...)
    required int repInSetNumber,            // Rep number within the set (1, 2, 3...)
    
    // Temporal data boundaries
    required int startSampleIndex,           // Start index in original temporal data
    required int endSampleIndex,             // End index in original temporal data
    required int sampleCount,                // Number of samples in this rep
    
    // Rep outcome and timing
    required RepEndingType endingType,       // How the rep ended
    required int repDurationMs,              // Total rep duration (including hold)
    int? workTimeMs,                         // Active work time (in target zone)
    
    // Force metrics for this rep
    required double maxForce,                // Peak force during rep
    required double avgForce,                // Average force during rep
    double? forceStdDev,                     // Force standard deviation
    double? timeInZone,                      // Time spent in target zone (percentage)
    
    // Event tracking
    required int eventCount,                 // Number of events during this rep
    
    // Compressed temporal data for this rep only
    required Uint8List compressedTemporalData,  // Compressed force + events for this rep
    required double compressionRatio,           // Achieved compression ratio
    
    // Timestamps
    required DateTime startTimestamp,        // When rep actually started
    DateTime? endTimestamp,                  // When rep ended (null if session ended mid-rep)
    
    // Metadata
    required DateTime createdAt,
    required DateTime updatedAt,
    
    // Optional analysis data
    Map<String, dynamic>? analysisMetadata,  // Additional computed metrics
  }) = _EnduranceRepBreakdownEntity;
}

/// Extensions for business logic
extension EnduranceRepBreakdownEntityX on EnduranceRepBreakdownEntity {
  /// Check if rep was completed successfully
  bool get wasSuccessful => endingType == RepEndingType.success;
  
  /// Check if rep was failed
  bool get wasFailed => endingType == RepEndingType.failed;
  
  /// Check if rep was skipped
  bool get wasSkipped => 
    endingType == RepEndingType.skip || 
    endingType == RepEndingType.restSkip ||
    endingType == RepEndingType.setRestSkip;
  
  /// Check if rep was incomplete (session ended mid-rep)
  bool get wasIncomplete => 
    endingType == RepEndingType.sessionEndMidRep;
  
  /// Get rep outcome as human-readable string
  String get outcomeDisplayText {
    switch (endingType) {
      case RepEndingType.success:
        return 'Success';
      case RepEndingType.failed:
        return 'Failed';
      case RepEndingType.skip:
        return 'Skipped';
      case RepEndingType.restSkip:
        return 'Rest Skipped';
      case RepEndingType.setRestSkip:
        return 'Set Rest Skipped';
      case RepEndingType.sessionEndMidRep:
        return 'Session Ended';
    }
  }
  
  /// Get hand as human-readable string
  String get handDisplayText {
    switch (hand) {
      case HandSelection.left:
        return 'Left';
      case HandSelection.right:
        return 'Right';
      case HandSelection.none:
        return 'Both';
    }
  }
  
  /// Calculate actual rep duration from timestamps
  Duration? get actualDuration {
    if (endTimestamp == null) return null;
    return endTimestamp!.difference(startTimestamp);
  }
  
  /// Get storage efficiency metrics
  Map<String, dynamic> get storageMetrics {
    final originalEstimatedSize = sampleCount * 8; // 8 bytes per sample estimate
    final spaceSaved = originalEstimatedSize - compressedTemporalData.length;
    final spaceSavedPercent = (spaceSaved / originalEstimatedSize * 100);
    
    return {
      'original_estimated_bytes': originalEstimatedSize,
      'compressed_bytes': compressedTemporalData.length,
      'compression_ratio': compressionRatio,
      'space_saved_bytes': spaceSaved,
      'space_saved_percent': spaceSavedPercent,
      'samples_per_byte': sampleCount / compressedTemporalData.length,
    };
  }
  
  /// Check if rep has valid temporal data
  bool get hasValidTemporalData => 
    compressedTemporalData.isNotEmpty && sampleCount > 0;
  
  /// Get rep identifier for display (e.g., "Set 2, Rep 3")
  String get displayIdentifier => 'Set $setNumber, Rep $repInSetNumber';
  
  /// Get unique rep key for sorting/grouping
  String get sortKey => '${setNumber.toString().padLeft(2, '0')}_${repInSetNumber.toString().padLeft(3, '0')}';
}