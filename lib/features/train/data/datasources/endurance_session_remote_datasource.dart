import '../../../../core/errors/failures.dart';
import '../../domain/repositories/endurance_session_repository.dart';
import '../models/endurance_session_model.dart';

abstract class EnduranceSessionRemoteDataSource {
  Future<EnduranceSessionModel> createEnduranceSession(EnduranceSessionModel session);
  Future<EnduranceSessionModel> getEnduranceSession(String sessionId);
  Future<List<EnduranceSessionModel>> getEnduranceSessions(String userId);
  Future<List<EnduranceSessionModel>> getRecentEnduranceSessions(String userId, {int limit = 10});
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<EnduranceSessionModel> updateEnduranceSession(EnduranceSessionModel session);
  Future<void> deleteEnduranceSession(String sessionId);
  
  // Device-specific filtering methods
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDevice(String userId, String deviceId);
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );
  
  // Profile-specific filtering methods
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByProfile(String userId, String profileName);
  
  // Statistics methods
  Future<EnduranceSessionStats> getEnduranceSessionStats(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  });
}

class EnduranceSessionRemoteDataSourceImpl implements EnduranceSessionRemoteDataSource {
  // For now, remote datasource methods will throw not implemented
  // PowerSync handles the remote sync automatically
  
  @override
  Future<EnduranceSessionModel> createEnduranceSession(EnduranceSessionModel session) async {
    throw const NetworkFailure('Remote creation not implemented', 'remote_not_implemented');
  }

  @override
  Future<EnduranceSessionModel> getEnduranceSession(String sessionId) async {
    throw const NetworkFailure('Remote get not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessions(String userId) async {
    throw const NetworkFailure('Remote get all not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getRecentEnduranceSessions(String userId, {int limit = 10}) async {
    throw const NetworkFailure('Remote get recent not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDateRange(
      String userId, DateTime startDate, DateTime endDate) async {
    throw const NetworkFailure('Remote get by date range not implemented', 'remote_not_implemented');
  }

  @override
  Future<EnduranceSessionModel> updateEnduranceSession(EnduranceSessionModel session) async {
    throw const NetworkFailure('Remote update not implemented', 'remote_not_implemented');
  }

  @override
  Future<void> deleteEnduranceSession(String sessionId) async {
    throw const NetworkFailure('Remote delete not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDevice(String userId, String deviceId) async {
    throw const NetworkFailure('Remote get by device not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDeviceAndDateRange(
      String userId, String deviceId, DateTime startDate, DateTime endDate) async {
    throw const NetworkFailure('Remote get by device and date range not implemented', 'remote_not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByProfile(String userId, String profileName) async {
    throw const NetworkFailure('Remote get by profile not implemented', 'remote_not_implemented');
  }

  @override
  Future<EnduranceSessionStats> getEnduranceSessionStats(
      String userId, {DateTime? startDate, DateTime? endDate}) async {
    throw const NetworkFailure('Remote get stats not implemented', 'remote_not_implemented');
  }
}