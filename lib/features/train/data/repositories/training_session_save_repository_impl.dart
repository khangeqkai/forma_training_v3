import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/training_session_save_repository.dart';
import '../datasources/training_session_save_local_datasource.dart';

class TrainingSessionSaveRepositoryImpl
    implements TrainingSessionSaveRepository {
  final TrainingSessionSaveLocalDataSource localDataSource;

  TrainingSessionSaveRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getLocalBreakdownRecords(
    String sessionTempId,
  ) async {
    try {
      final records =
          await localDataSource.getLocalBreakdownRecords(sessionTempId);
      return Right(records);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to load session data: $e',
        'load_breakdown_records_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> persistSession({
    required String sessionId,
    required String userId,
    required String sessionTempId,
    required String trainingProfileSnapshotJson,
    String? sessionRating,
    String? deviceSnapshotJson,
    String? notes,
    String? climbingMetricsSnapshotJson,
    required String completionMapJson,
    required double sessionDuration,
    required bool allRepsCompleted,
    required String startedAt,
    required String completedAt,
    required List<Map<String, dynamic>> breakdownRecords,
  }) async {
    try {
      await localDataSource.persistSession(
        sessionId: sessionId,
        userId: userId,
        sessionTempId: sessionTempId,
        trainingProfileSnapshotJson: trainingProfileSnapshotJson,
        sessionRating: sessionRating,
        deviceSnapshotJson: deviceSnapshotJson,
        notes: notes,
        climbingMetricsSnapshotJson: climbingMetricsSnapshotJson,
        completionMapJson: completionMapJson,
        sessionDuration: sessionDuration,
        allRepsCompleted: allRepsCompleted,
        startedAt: startedAt,
        completedAt: completedAt,
        breakdownRecords: breakdownRecords,
      );
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to save session: $e',
        'persist_session_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> discardSession(String sessionTempId) async {
    try {
      await localDataSource.discardSession(sessionTempId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to discard session: $e',
        'discard_session_failed',
      ));
    }
  }
}
