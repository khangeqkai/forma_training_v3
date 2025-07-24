import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/climbing_metrics_model.dart';

abstract class ClimbingMetricsLocalDataSource {
  Future<ClimbingMetricsModel> createClimbingMetrics(
      ClimbingMetricsModel metrics);
  Future<ClimbingMetricsModel> createClimbingMetricsWithId(
      ClimbingMetricsModel metrics);
  Future<ClimbingMetricsModel?> getClimbingMetrics(String userId);
  Future<ClimbingMetricsModel> updateClimbingMetrics(
      ClimbingMetricsModel metrics);
  Future<void> deleteClimbingMetrics(String userId);
  Stream<ClimbingMetricsModel?> watchClimbingMetrics(String userId);
}

class ClimbingMetricsLocalDataSourceImpl
    implements ClimbingMetricsLocalDataSource {
  @override
  Future<ClimbingMetricsModel> createClimbingMetrics(
      ClimbingMetricsModel metrics) async {
    try {
      final results = await db.execute('''
        INSERT INTO $climbingMetricsTable(
          id, user_id, gender, weight_kg, height_cm,
          bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        metrics.userId,
        metrics.gender,
        metrics.weightKg,
        metrics.heightCm,
        metrics.boulderingScale,
        metrics.boulderingGrade,
        metrics.sportClimbingScale,
        metrics.sportClimbingGrade,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create climbing metrics',
            'create_climbing_metrics_failed');
      }

      final createdMetrics = ClimbingMetricsModelX.fromRow(results.first);

      return createdMetrics;
    } catch (e) {
      throw const DatabaseFailure('Failed to create climbing metrics',
          'create_climbing_metrics_failed');
    }
  }

  @override
  Future<ClimbingMetricsModel> createClimbingMetricsWithId(
      ClimbingMetricsModel metrics) async {
    try {
      final results = await db.execute('''
        INSERT INTO $climbingMetricsTable(
          id, user_id, gender, weight_kg, height_cm,
          bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade,
          created_at, updated_at
        ) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        RETURNING *
      ''', [
        metrics.id,
        metrics.userId,
        metrics.gender,
        metrics.weightKg,
        metrics.heightCm,
        metrics.boulderingScale,
        metrics.boulderingGrade,
        metrics.sportClimbingScale,
        metrics.sportClimbingGrade,
        metrics.createdAt.toIso8601String(),
        metrics.updatedAt.toIso8601String(),
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create climbing metrics with ID',
            'create_climbing_metrics_with_id_failed');
      }

      final createdMetrics = ClimbingMetricsModelX.fromRow(results.first);

      return createdMetrics;
    } catch (e) {
      throw const DatabaseFailure('Failed to create climbing metrics with ID',
          'create_climbing_metrics_with_id_failed');
    }
  }

  @override
  Future<ClimbingMetricsModel?> getClimbingMetrics(String userId) async {
    try {
      final results = await db.execute(
          'SELECT * FROM $climbingMetricsTable WHERE user_id = ?', [userId]);

      if (results.isEmpty) {
        return null;
      }

      final result = results.first;

      try {
        final metrics = ClimbingMetricsModelX.fromRow(result);

        return metrics;
      } catch (fromRowError) {
        rethrow;
      }
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get climbing metrics', 'get_climbing_metrics_failed');
    }
  }

  @override
  Future<ClimbingMetricsModel> updateClimbingMetrics(
      ClimbingMetricsModel metrics) async {
    try {
      final results = await db.execute('''
        UPDATE $climbingMetricsTable 
        SET gender = ?, weight_kg = ?, height_cm = ?,
            bouldering_scale = ?, bouldering_grade = ?, sport_climbing_scale = ?, sport_climbing_grade = ?, 
            updated_at = datetime()
        WHERE user_id = ?
        RETURNING *
      ''', [
        metrics.gender,
        metrics.weightKg,
        metrics.heightCm,
        metrics.boulderingScale,
        metrics.boulderingGrade,
        metrics.sportClimbingScale,
        metrics.sportClimbingGrade,
        metrics.userId,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
            'Failed to update climbing metrics - metrics not found',
            'update_climbing_metrics_not_found');
      }

      final firstResult = results.first;
      final updatedMetrics = ClimbingMetricsModelX.fromRow(firstResult);

      return updatedMetrics;
    } catch (e) {
      throw const DatabaseFailure('Failed to update climbing metrics',
          'update_climbing_metrics_failed');
    }
  }

  @override
  Future<void> deleteClimbingMetrics(String userId) async {
    try {
      await db.execute(
          'DELETE FROM $climbingMetricsTable WHERE user_id = ?', [userId]);
    } catch (e) {
      throw const DatabaseFailure('Failed to delete climbing metrics',
          'delete_climbing_metrics_failed');
    }
  }

  @override
  Stream<ClimbingMetricsModel?> watchClimbingMetrics(String userId) {
    return db.watch('SELECT * FROM $climbingMetricsTable WHERE user_id = ?',
        parameters: [userId]).map((results) {
      if (results.isEmpty) {
        return null;
      }

      try {
        final firstResult = results.first;
        final metrics = ClimbingMetricsModelX.fromRow(firstResult);

        return metrics;
      } catch (e) {
        return null;
      }
    });
  }
}
