import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../models/training_device_model.dart';

abstract class TrainingDeviceRemoteDataSource {
  Future<TrainingDeviceModel> createTrainingDevice(TrainingDeviceModel device);
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(String userId);
  Future<void> deleteTrainingDevice(String deviceId);
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId);
}

class TrainingDeviceRemoteDataSourceImpl implements TrainingDeviceRemoteDataSource {
  final SupabaseClient supabaseClient;

  TrainingDeviceRemoteDataSourceImpl({required this.supabaseClient});

  /// Id of the signed-in user. Single-row queries filter on it as well as on
  /// the row id, so they never rely on row-level security alone.
  String _requireUserId() {
    final user = supabaseClient.auth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        'Sign in to access training devices.',
        'training_device_not_signed_in',
      );
    }
    return user.id;
  }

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
  Future<void> deleteTrainingDevice(String deviceId) async {
    final userId = _requireUserId();
    try {
      await supabaseClient
          .from(trainingDevicesTable)
          .delete()
          .eq('id', deviceId)
          .eq('user_id', userId);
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
    final userId = _requireUserId();
    try {
      final response = await supabaseClient
          .from(trainingDevicesTable)
          .select()
          .eq('id', deviceId)
          .eq('user_id', userId)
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