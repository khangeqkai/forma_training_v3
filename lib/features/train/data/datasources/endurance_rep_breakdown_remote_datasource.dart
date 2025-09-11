import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/endurance_rep_breakdown_entity_minimal.dart';
import '../models/endurance_rep_breakdown_model_minimal.dart';

/// Abstract class for remote rep breakdown data operations
abstract class EnduranceRepBreakdownRemoteDataSource {
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> createRepBreakdown(EnduranceRepBreakdownEntityMinimal breakdown);
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> updateRepBreakdown(EnduranceRepBreakdownEntityMinimal breakdown);
  Future<Either<Failure, void>> deleteRepBreakdown(String breakdownId);
  Future<Either<Failure, void>> deleteRepBreakdownsBySession(String enduranceSessionId);
}

/// Supabase implementation for remote rep breakdown data
class EnduranceRepBreakdownRemoteDataSourceImpl implements EnduranceRepBreakdownRemoteDataSource {
  
  @override
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> createRepBreakdown(EnduranceRepBreakdownEntityMinimal breakdown) async {
    try {
      // Convert entity to model for database insertion
      final model = enduranceRepBreakdownModelMinimalFromEntity(breakdown);
      
      // Insert into Supabase
      final response = await Supabase.instance.client
        .from('endurance_breakdown')
        .insert(model.toJson())
        .select()
        .single();
      
      // Convert back to entity
      final savedModel = EnduranceRepBreakdownModelMinimal.fromJson(response);
      return Right(savedModel.toEntity());
      
    } catch (e) {
      return Left(DatabaseFailure('Failed to create rep breakdown: $e', 'create_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, EnduranceRepBreakdownEntityMinimal>> updateRepBreakdown(EnduranceRepBreakdownEntityMinimal breakdown) async {
    try {
      final model = enduranceRepBreakdownModelMinimalFromEntity(breakdown);
      
      final response = await Supabase.instance.client
        .from('endurance_breakdown')
        .update(model.toJson())
        .eq('id', breakdown.id)
        .select()
        .single();
      
      final updatedModel = EnduranceRepBreakdownModelMinimal.fromJson(response);
      return Right(updatedModel.toEntity());
      
    } catch (e) {
      return Left(DatabaseFailure('Failed to update rep breakdown: $e', 'update_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRepBreakdown(String breakdownId) async {
    try {
      await Supabase.instance.client
        .from('endurance_breakdown')
        .delete()
        .eq('id', breakdownId);
      
      return const Right(null);
      
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete rep breakdown: $e', 'delete_rep_breakdown_failed'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRepBreakdownsBySession(String enduranceSessionId) async {
    try {
      await Supabase.instance.client
        .from('endurance_breakdown')
        .delete()
        .eq('endurance_session_id', enduranceSessionId);
      
      return const Right(null);
      
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete rep breakdowns by session: $e', 'delete_rep_breakdowns_by_session_failed'));
    }
  }
}