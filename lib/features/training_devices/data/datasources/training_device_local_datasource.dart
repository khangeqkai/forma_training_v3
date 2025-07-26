import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/training_device_model.dart';

abstract class TrainingDeviceLocalDataSource {
  Future<TrainingDeviceModel> createTrainingDevice(TrainingDeviceModel device);
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(String userId);
  Future<TrainingDeviceModel> updateTrainingDevice(TrainingDeviceModel device);
  Future<void> deleteTrainingDevice(String deviceId);
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId);
}

class TrainingDeviceLocalDataSourceImpl implements TrainingDeviceLocalDataSource {

  @override
  Future<TrainingDeviceModel> createTrainingDevice(TrainingDeviceModel device) async {
    try {
      final results = await db.execute('''
        INSERT INTO $trainingDevicesTable (
          id, user_id, size_mm, nickname, color_hex, is_default, created_at, updated_at
        ) VALUES (uuid(), ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        device.userId,
        device.sizeMm,
        device.nickname,
        device.colorHex,
        device.isDefault ? 1 : 0,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
          'Failed to create training device locally',
          'create_training_device_local_failed',
        );
      }

      return TrainingDeviceModelX.fromRow(results.first);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to create training device locally',
        'create_training_device_local_failed',
      );
    }
  }

  @override
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(String userId) async {
    try {
      final results = await db.getAll('''
        SELECT * FROM $trainingDevicesTable 
        WHERE user_id = ? 
        ORDER BY created_at DESC
      ''', [userId]);

      return results.map((row) => TrainingDeviceModelX.fromRow(row)).toList();
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get user training devices locally',
        'get_user_training_devices_local_failed',
      );
    }
  }

  @override
  Future<TrainingDeviceModel> updateTrainingDevice(TrainingDeviceModel device) async {
    try {
      await db.execute('''
        UPDATE $trainingDevicesTable 
        SET size_mm = ?, nickname = ?, color_hex = ?, is_default = ?, updated_at = datetime()
        WHERE id = ?
      ''', [
        device.sizeMm,
        device.nickname,
        device.colorHex,
        device.isDefault ? 1 : 0,
        device.id,
      ]);

      return device.copyWith(updatedAt: DateTime.now());
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to update training device locally',
        'update_training_device_local_failed',
      );
    }
  }

  @override
  Future<void> deleteTrainingDevice(String deviceId) async {
    try {
      await db.execute('''
        DELETE FROM $trainingDevicesTable WHERE id = ?
      ''', [deviceId]);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to delete training device locally',
        'delete_training_device_local_failed',
      );
    }
  }

  @override
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId) async {
    try {
      final result = await db.getOptional('''
        SELECT * FROM $trainingDevicesTable WHERE id = ?
      ''', [deviceId]);

      return result != null ? TrainingDeviceModelX.fromRow(result) : null;
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get training device locally',
        'get_training_device_local_failed',
      );
    }
  }
}