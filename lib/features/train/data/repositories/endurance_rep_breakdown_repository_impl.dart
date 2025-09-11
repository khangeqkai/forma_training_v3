import 'package:flutter/foundation.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/endurance_rep_breakdown_entity_minimal.dart';
import '../../domain/repositories/endurance_rep_breakdown_repository.dart';
import '../datasources/endurance_rep_breakdown_local_datasource.dart';
import '../datasources/endurance_rep_breakdown_remote_datasource.dart';

/// Implementation of EnduranceRepBreakdownRepository
/// 
/// Handles data operations for individual rep breakdowns with local/remote sync
class EnduranceRepBreakdownRepositoryImpl implements EnduranceRepBreakdownRepository {
  final EnduranceRepBreakdownLocalDataSource localDataSource;
  final EnduranceRepBreakdownRemoteDataSource remoteDataSource;
  
  EnduranceRepBreakdownRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> createRepBreakdown(
    EnduranceRepBreakdownEntityMinimal breakdown
  ) async {
    try {
      debugPrint('📊 [RepBreakdownRepo] Creating rep breakdown: ${breakdown.id}');
      
      // Save to remote first (PowerSync will handle local sync)
      final result = await remoteDataSource.createRepBreakdown(breakdown);
      
      return result.fold(
        (failure) {
          debugPrint('❌ [RepBreakdownRepo] Remote save failed: ${failure.message}');
          return Left(failure);
        },
        (savedBreakdown) {
          debugPrint('✅ [RepBreakdownRepo] Rep breakdown created: ${savedBreakdown.id}');
          return Right(savedBreakdown);
        },
      );
    } catch (e) {
      debugPrint('❌ [RepBreakdownRepo] Exception creating rep breakdown: $e');
      return Left(DatabaseFailure('Failed to create rep breakdown: $e', 'create_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsBySession(
    String enduranceSessionId
  ) async {
    try {
      debugPrint('📊 [RepBreakdownRepo] Getting rep breakdowns for session: $enduranceSessionId');
      
      // Query local first (PowerSync keeps it synced)
      final result = await localDataSource.getRepBreakdownsBySession(enduranceSessionId);
      
      return result.fold(
        (failure) {
          debugPrint('❌ [RepBreakdownRepo] Local query failed: ${failure.message}');
          return Left(failure);
        },
        (breakdowns) {
          debugPrint('✅ [RepBreakdownRepo] Found ${breakdowns.length} rep breakdowns');
          return Right(breakdowns);
        },
      );
    } catch (e) {
      debugPrint('❌ [RepBreakdownRepo] Exception getting rep breakdowns: $e');
      return Left(DatabaseFailure('Failed to get rep breakdowns: $e', 'get_rep_breakdowns_failed'));
    }
  }

  @override
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> getRepBreakdown(
    String breakdownId
  ) async {
    try {
      final result = await localDataSource.getRepBreakdown(breakdownId);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep breakdown: $e', 'get_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsBySet(
    String enduranceSessionId,
    int setNumber
  ) async {
    try {
      final result = await localDataSource.getRepBreakdownsBySet(enduranceSessionId, setNumber);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep breakdowns by set: $e', 'get_rep_breakdowns_by_set_failed'));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsByHand(
    String enduranceSessionId,
    String hand
  ) async {
    try {
      final result = await localDataSource.getRepBreakdownsByHand(enduranceSessionId, hand);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep breakdowns by hand: $e', 'get_rep_breakdowns_by_hand_failed'));
    }
  }

  @override
  Future<Either<Failure, List<EnduranceRepBreakdownEntityMinimal>>> getRepBreakdownsByOutcome(
    String enduranceSessionId,
    String endingType
  ) async {
    try {
      final result = await localDataSource.getRepBreakdownsByOutcome(enduranceSessionId, endingType);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep breakdowns by outcome: $e', 'get_rep_breakdowns_by_outcome_failed'));
    }
  }

  @override
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> updateRepBreakdown(
    EnduranceRepBreakdownEntityMinimal breakdown
  ) async {
    try {
      final result = await remoteDataSource.updateRepBreakdown(breakdown);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to update rep breakdown: $e', 'update_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRepBreakdown(
    String breakdownId
  ) async {
    try {
      final result = await remoteDataSource.deleteRepBreakdown(breakdownId);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete rep breakdown: $e', 'delete_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRepBreakdownsBySession(
    String enduranceSessionId
  ) async {
    try {
      final result = await remoteDataSource.deleteRepBreakdownsBySession(enduranceSessionId);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete rep breakdowns by session: $e', 'delete_rep_breakdowns_by_session_failed'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getRepBreakdownStats(
    String enduranceSessionId
  ) async {
    try {
      final result = await localDataSource.getRepBreakdownStats(enduranceSessionId);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep breakdown stats: $e', 'get_rep_breakdown_stats_failed'));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> getRepTemporalData(
    String breakdownId
  ) async {
    try {
      final result = await localDataSource.getRepTemporalData(breakdownId);
      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to get rep temporal data: $e', 'get_rep_temporal_data_failed'));
    }
  }
}