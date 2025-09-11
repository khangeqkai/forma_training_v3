import 'dart:typed_data';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_rep_breakdown_entity_minimal.dart';

/// Repository interface for endurance rep breakdown operations
abstract class EnduranceRepBreakdownRepository {
  
  /// Create a new rep breakdown record
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> createRepBreakdown(
    EnduranceRepBreakdownEntityMinimal breakdown
  );
  
  /// Get all rep breakdowns for a specific endurance session
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsBySession(
    String enduranceSessionId
  );
  
  /// Get a specific rep breakdown by ID
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> getRepBreakdown(
    String breakdownId
  );
  
  /// Get rep breakdowns for a session, filtered by set number
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsBySet(
    String enduranceSessionId,
    int setNumber
  );
  
  /// Get rep breakdowns for a session, filtered by hand selection
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsByHand(
    String enduranceSessionId,
    String hand // 'left', 'right', 'none'
  );
  
  /// Get rep breakdowns for a session, filtered by outcome type
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsByOutcome(
    String enduranceSessionId,
    String endingType // 'success', 'failed', 'skip', etc.
  );
  
  /// Update an existing rep breakdown
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> updateRepBreakdown(
    EnduranceRepBreakdownEntityMinimal breakdown
  );
  
  /// Delete a rep breakdown
  Future<Either<Failure, void>> deleteRepBreakdown(
    String breakdownId
  );
  
  /// Delete all rep breakdowns for a session
  Future<Either<Failure, void>> deleteRepBreakdownsBySession(
    String enduranceSessionId
  );
  
  /// Get rep breakdown statistics for a session
  Future<Either<Failure, Map<String, dynamic>>> getRepBreakdownStats(
    String enduranceSessionId
  );
  
  /// Get compressed temporal data for a specific rep
  Future<Either<Failure, Uint8List>> getRepTemporalData(
    String breakdownId
  );
}