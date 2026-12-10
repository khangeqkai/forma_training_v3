import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs connect and disconnect. The controller owns the state: it sets the
/// "connecting"/"disconnecting" step itself, and this reports the outcome.
/// Errors arrive as [Failure]s, so retry decisions can use their code.
class BleDeviceConnectionManager {
  final Ref _ref;

  BleDeviceConnectionManager(this._ref);

  Future<void> connectToDevice({
    required BleDeviceEntity device,
    required void Function(Failure) onError,
    required void Function(BleDeviceEntity) onSuccess,
  }) async {
    try {
      final result = await _ref.read(connectToDeviceUsecaseProvider).call(device.id);
      result.fold(onError, (_) => onSuccess(device));
    } catch (error) {
      onError(DeviceFailure('$error', 'connection_failed'));
    }
  }

  Future<void> disconnectDevice({
    required BleDeviceEntity device,
    required void Function(Failure) onError,
    required void Function(BleDeviceEntity) onSuccess,
  }) async {
    try {
      final result =
          await _ref.read(disconnectDeviceUsecaseProvider).call(device.id);
      result.fold(onError, (_) => onSuccess(device));
    } catch (error) {
      onError(DeviceFailure('$error', 'disconnection_failed'));
    }
  }

  /// The devices connected now. Throws the failure when they can't be read:
  /// an empty list would claim none are connected.
  Future<List<BleDeviceEntity>> getConnectedDevices() async {
    final result =
        await _ref.read(connectToDeviceUsecaseProvider).getConnectedDevices();
    return result.fold((failure) => throw failure, (devices) => devices);
  }
}
