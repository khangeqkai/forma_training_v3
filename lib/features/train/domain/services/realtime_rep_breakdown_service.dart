import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../entities/training_event_entity.dart';
import '../entities/endurance_rep_breakdown_entity_minimal.dart';
import '../repositories/endurance_rep_breakdown_repository.dart';
import '../../data/services/optimized_endurance_compression_service.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';

/// Real-time rep breakdown service for immediate rep processing and saving
/// 
/// This service processes and saves individual rep breakdowns immediately as reps complete,
/// rather than post-processing from temporal blob. This provides:
/// - Independent processing: No dependency on temporal blob
/// - Real-time saving: Each rep saved as it completes
/// - Better performance: No large temporal blob decompression
/// - Memory efficiency: Process and clear data per rep
/// - Robust error handling: Individual rep failures don't affect others
class RealTimeRepBreakdownService {
  final EnduranceRepBreakdownRepository _breakdownRepository;
  
  // Track current rep state for debugging  
  String? _currentSessionId;
  
  RealTimeRepBreakdownService({
    required EnduranceRepBreakdownRepository breakdownRepository,
  }) : _breakdownRepository = breakdownRepository;

  /// Save completed rep breakdown immediately when rep finishes (simplified version)
  Future<Either<Failure, void>> saveCompletedRep({
    required String sessionId,
    required String userId,
    required HandSelection hand,
    required int setNumber,
    required int repNumber,
    required List<double> forceData, // ✅ Simplified: just force values
    required double maxForce, // ✅ Simplified: pre-calculated max
  }) async {
    try {
      debugPrint('🔄 [RealTimeRep] Processing rep: $hand set $setNumber rep $repNumber');
      debugPrint('  - Force data: ${forceData.length} samples');
      debugPrint('  - Max force: ${maxForce.toStringAsFixed(1)}kg');
      
      // Check if this rep has any meaningful force data (above 5kg threshold)
      if (maxForce < 5.0) {
        debugPrint('⚠️ [RealTimeRep] Rep has no meaningful force (max: ${maxForce.toStringAsFixed(1)}kg < 5kg) - skipping save');
        return const Right(null); // Not an error, just empty rep
      }
      
      debugPrint('✅ [RealTimeRep] Rep has meaningful force data - proceeding with compression');
      
      // Convert simple force data to format expected by compression service
      final forceDataTuples = forceData.map((force) => (force, HandSelection.none)).toList();
      
      // Compress individual rep data (no events needed for simplified approach)
      final compressedData = await OptimizedEnduranceCompressionService.compress(
        forceData: forceDataTuples,
        events: <TrainingEventEntity>[], // Empty events list
      );
      
      if (compressedData == null) {
        debugPrint('❌ [RealTimeRep] Failed to compress rep data');
        return const Left(StorageFailure('Failed to compress rep data', 'rep_compression_failed'));
      }
      
      debugPrint('🗜️ [RealTimeRep] Compressed rep data: ${compressedData.length} bytes');
      
      // Create rep breakdown entity
      final breakdown = EnduranceRepBreakdownEntityMinimal(
        id: const Uuid().v4(), // Generate clean UUID
        userId: userId,
        enduranceSessionId: sessionId,
        hand: hand,
        setNumber: setNumber,
        repInSetNumber: repNumber,
        compressedTemporalData: compressedData,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      // Save to database immediately
      final result = await _breakdownRepository.createRepBreakdown(breakdown);
      
      return result.fold(
        (failure) {
          debugPrint('❌ [RealTimeRep] Failed to save rep breakdown: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('✅ [RealTimeRep] Successfully saved rep breakdown: $hand set $setNumber rep $repNumber');
          return const Right(null);
        },
      );
      
    } catch (e, stackTrace) {
      debugPrint('❌ [RealTimeRep] Exception during rep processing: $e');
      debugPrint('Stack trace: $stackTrace');
      return Left(DatabaseFailure('Exception during rep breakdown processing: $e', 'realtime_rep_exception'));
    }
  }
  
  /// Clean up all rep breakdowns for a session (used when user discards session)
  Future<Either<Failure, void>> cleanupSessionBreakdowns(String sessionId) async {
    try {
      debugPrint('🧹 [RealTimeRep] Cleaning up rep breakdowns for session: $sessionId');
      
      final result = await _breakdownRepository.deleteRepBreakdownsBySession(sessionId);
      
      return result.fold(
        (failure) {
          debugPrint('❌ [RealTimeRep] Failed to cleanup session breakdowns: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('✅ [RealTimeRep] Successfully cleaned up session breakdowns: $sessionId');
          return const Right(null);
        },
      );
      
    } catch (e) {
      debugPrint('❌ [RealTimeRep] Exception during cleanup: $e');
      return Left(DatabaseFailure('Exception during session cleanup: $e', 'realtime_cleanup_exception'));
    }
  }
  
  /// Set current session for tracking (optional, for debugging)
  void setCurrentSession(String sessionId) {
    _currentSessionId = sessionId;
    debugPrint('🔗 [RealTimeRep] Set current session: $sessionId');
  }
  
  /// Clear current session tracking
  void clearCurrentSession() {
    _currentSessionId = null;
    // _currentRepStartSampleIndex = null; // REMOVED
    debugPrint('🧹 [RealTimeRep] Cleared session tracking');
  }
  
  /// Get current session ID (for debugging)
  String? get currentSessionId => _currentSessionId;
}