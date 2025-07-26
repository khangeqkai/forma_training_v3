import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../models/training_device_model.dart';

abstract class TrainingDeviceRemoteDataSource {
  Future<TrainingDeviceModel> createTrainingDevice(TrainingDeviceModel device);
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(String userId);
  Future<TrainingDeviceModel> updateTrainingDevice(TrainingDeviceModel device);
  Future<void> deleteTrainingDevice(String deviceId);
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId);
}

class TrainingDeviceRemoteDataSourceImpl implements TrainingDeviceRemoteDataSource {
  final SupabaseClient supabaseClient;

  TrainingDeviceRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<TrainingDeviceModel> createTrainingDevice(TrainingDeviceModel device) async {
    try {
      final response = await supabaseClient
          .from(trainingDevicesTable)
          .insert(device.toJson())
          .select()
          .single();

      return TrainingDeviceModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw DatabaseFailure(
        'Failed to create training device: ${e.message}',
        'create_training_device_remote_failed',
      );
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to create training device remotely',
        'create_training_device_remote_failed',
      );
    }
  }

  @override
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(String userId) async {
    try {
      final response = await supabaseClient
          .from(trainingDevicesTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => TrainingDeviceModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw DatabaseFailure(
        'Failed to get user training devices: ${e.message}',
        'get_user_training_devices_remote_failed',
      );
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get user training devices remotely',
        'get_user_training_devices_remote_failed',
      );
    }
  }

  @override
  Future<TrainingDeviceModel> updateTrainingDevice(TrainingDeviceModel device) async {
    try {
      final updatedDevice = device.copyWith(updatedAt: DateTime.now());
      
      final response = await supabaseClient
          .from(trainingDevicesTable)
          .update(updatedDevice.toJson())
          .eq('id', device.id)
          .select()
          .single();

      return TrainingDeviceModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw DatabaseFailure(
        'Failed to update training device: ${e.message}',
        'update_training_device_remote_failed',
      );
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to update training device remotely',
        'update_training_device_remote_failed',
      );
    }
  }

  @override
  Future<void> deleteTrainingDevice(String deviceId) async {
    try {
      await supabaseClient
          .from(trainingDevicesTable)
          .delete()
          .eq('id', deviceId);
    } on PostgrestException catch (e) {
      throw DatabaseFailure(
        'Failed to delete training device: ${e.message}',
        'delete_training_device_remote_failed',
      );
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to delete training device remotely',
        'delete_training_device_remote_failed',
      );
    }
  }

  @override
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId) async {
    try {
      final response = await supabaseClient
          .from(trainingDevicesTable)
          .select()
          .eq('id', deviceId)
          .maybeSingle();

      return response != null ? TrainingDeviceModel.fromJson(response) : null;
    } on PostgrestException catch (e) {
      throw DatabaseFailure(
        'Failed to get training device: ${e.message}',
        'get_training_device_remote_failed',
      );
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get training device remotely',
        'get_training_device_remote_failed',
      );
    }
  }
}