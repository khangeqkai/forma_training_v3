import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/training_profile_model.dart';

abstract class TrainingProfileLocalDataSource {
  Future<TrainingProfileModel> createTrainingProfile(TrainingProfileModel profile);
  Future<List<TrainingProfileModel>> getUserTrainingProfiles(String userId);
  Future<void> deleteTrainingProfile(String profileId);
  Future<TrainingProfileModel?> getTrainingProfile(String profileId);
  Future<TrainingProfileModel> updateTrainingProfile(TrainingProfileModel profile);
}

class TrainingProfileLocalDataSourceImpl implements TrainingProfileLocalDataSource {
  @override
  Future<TrainingProfileModel> createTrainingProfile(TrainingProfileModel profile) async {
    try {
      final results = await db.execute('''
        INSERT INTO $trainingProfilesTable (
          id, user_id, name, device_id, target_power_mode, repetitions_json, created_at, updated_at
        ) VALUES (uuid(), ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        profile.userId,
        profile.name,
        profile.deviceId,
        profile.targetPowerMode,
        profile.repetitionsJson,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
          'Failed to create training profile locally',
          'create_training_profile_local_failed',
        );
      }

      return TrainingProfileModelX.fromRow(results.first);
    } catch (e) {
      // Check if error is due to unique constraint violation
      final errorMessage = e.toString().toLowerCase();
      if (errorMessage.contains('unique') || errorMessage.contains('constraint')) {
        throw const DatabaseFailure(
          'A profile with this name already exists',
          'duplicate_profile_name',
        );
      }

      throw const DatabaseFailure(
        'Failed to create training profile locally',
        'create_training_profile_local_failed',
      );
    }
  }

  @override
  Future<List<TrainingProfileModel>> getUserTrainingProfiles(String userId) async {
    try {
      final results = await db.getAll('''
        SELECT * FROM $trainingProfilesTable
        WHERE user_id = ?
        ORDER BY created_at DESC
      ''', [userId]);

      return results.map((row) => TrainingProfileModelX.fromRow(row)).toList();
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get user training profiles locally',
        'get_user_training_profiles_local_failed',
      );
    }
  }

  @override
  Future<void> deleteTrainingProfile(String profileId) async {
    try {
      await db.execute('''
        DELETE FROM $trainingProfilesTable WHERE id = ?
      ''', [profileId]);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to delete training profile locally',
        'delete_training_profile_local_failed',
      );
    }
  }

  @override
  Future<TrainingProfileModel?> getTrainingProfile(String profileId) async {
    try {
      final result = await db.getOptional('''
        SELECT * FROM $trainingProfilesTable WHERE id = ?
      ''', [profileId]);

      return result != null ? TrainingProfileModelX.fromRow(result) : null;
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get training profile locally',
        'get_training_profile_local_failed',
      );
    }
  }

  @override
  Future<TrainingProfileModel> updateTrainingProfile(TrainingProfileModel profile) async {
    try {
      final results = await db.execute('''
        UPDATE $trainingProfilesTable
        SET name = ?,
            device_id = ?,
            target_power_mode = ?,
            repetitions_json = ?,
            updated_at = datetime()
        WHERE id = ?
        RETURNING *
      ''', [
        profile.name,
        profile.deviceId,
        profile.targetPowerMode,
        profile.repetitionsJson,
        profile.id,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
          'Failed to update training profile locally',
          'update_training_profile_local_failed',
        );
      }

      return TrainingProfileModelX.fromRow(results.first);
    } catch (e) {
      // Check if error is due to unique constraint violation
      final errorMessage = e.toString().toLowerCase();
      if (errorMessage.contains('unique') || errorMessage.contains('constraint')) {
        throw const DatabaseFailure(
          'A profile with this name already exists',
          'duplicate_profile_name',
        );
      }

      throw const DatabaseFailure(
        'Failed to update training profile locally',
        'update_training_profile_local_failed',
      );
    }
  }
}
