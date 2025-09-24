import '../../../../core/errors/failures.dart';
import '../models/sustainable_force_session_model.dart';

abstract class SustainableForceSessionRemoteDataSource {
  Future<SustainableForceSessionModel> createSustainableForceSession(SustainableForceSessionModel session);
  Future<SustainableForceSessionModel> getSustainableForceSession(String sessionId);
  Future<List<SustainableForceSessionModel>> getSustainableForceSessions(String userId);
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<SustainableForceSessionModel> updateSustainableForceSession(SustainableForceSessionModel session);
  Future<void> deleteSustainableForceSession(String sessionId);
}

class SustainableForceSessionRemoteDataSourceImpl implements SustainableForceSessionRemoteDataSource {
  @override
  Future<SustainableForceSessionModel> createSustainableForceSession(SustainableForceSessionModel session) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }

  @override
  Future<SustainableForceSessionModel> getSustainableForceSession(String sessionId) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessions(String userId) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }

  @override
  Future<SustainableForceSessionModel> updateSustainableForceSession(SustainableForceSessionModel session) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }

  @override
  Future<void> deleteSustainableForceSession(String sessionId) async {
    // PowerSync handles remote sync automatically
    // This is a placeholder for potential direct Supabase operations
    throw const NetworkFailure(
      'Remote operations handled by PowerSync',
      'remote_not_implemented',
    );
  }
}