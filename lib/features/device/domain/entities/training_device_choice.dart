import 'ble_device_entity.dart';
import 'device_connection_state.dart';

/// Thrown when a session would start with more than one device connected:
/// which one to train on is the user's choice, never a guess.
class SeveralDevicesConnected implements Exception {
  const SeveralDevicesConnected(this.count);
  final int count;

  String get message =>
      '$count devices are connected. Disconnect the ones you are not '
      'training with, then start again.';

  @override
  String toString() => message;
}

extension TrainingDeviceChoice on DeviceConnectionState {
  /// The device a new session streams from: the only connected one. Null
  /// when none is connected; throws [SeveralDevicesConnected] when more
  /// than one is. Once a session runs, follow its own device
  /// (`TrainingLinkController.sessionDeviceId`), not this list.
  BleDeviceEntity? get trainingDevice => switch (connectedDevices) {
        [] => null,
        [final only] => only,
        final several => throw SeveralDevicesConnected(several.length),
      };

  /// Whether [deviceId] is connected.
  bool isConnected(String deviceId) =>
      connectedDevices.any((device) => device.id == deviceId);
}
