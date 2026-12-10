import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ble_constants.dart';
import '../../presentation/providers/ble_testing_providers.dart';

class TrainingBleManager {
  final Ref ref;

  TrainingBleManager(this.ref);

  /// Check if training characteristics are available
  Future<bool> checkTrainingCharacteristics(String deviceId) async {
    try {
      // First ensure the BLE testing controller is initialized
      await ref
          .read(bleTestingControllerProvider.notifier)
          .initializeWithDevice(deviceId);

      // Wait a moment for initialization to complete
      await Future.delayed(
          const Duration(milliseconds: 1000)); // Increased delay

      // Check if training characteristics are available
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      final hasTrainingChars =
          bleTestingDataSource.hasTrainingCharacteristics();

      // If not found, let's try to trigger characteristic discovery
      if (!hasTrainingChars) {
        await ref
            .read(bleTestingControllerProvider.notifier)
            .discoverCharacteristics();
        await Future.delayed(const Duration(milliseconds: 500));

        final hasTrainingCharsAfterDiscovery =
            bleTestingDataSource.hasTrainingCharacteristics();

        return hasTrainingCharsAfterDiscovery;
      }

      return hasTrainingChars;
    } catch (e) {
      return false;
    }
  }

  /// Send start command to device.
  ///
  /// Throws when the write fails: without it the device never streams, and a
  /// session that carried on would show a running timer with no data.
  Future<void> sendStartCommand() async {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    final result = await bleTestingDataSource.writeCharacteristic(
      BleConstants.trainingModeControlUuid,
      BleConstants.trainingModeStart.toString(),
    );
    result.when(
      success: (_, __) {},
      error: (_, message) =>
          throw Exception('Failed to start training on the device: $message'),
    );
  }

  /// Send stop command to device.
  ///
  /// A failed write is not an error: it fails when the device is already
  /// gone, and a device that is gone has stopped streaming.
  Future<void> sendStopCommand() async {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    await bleTestingDataSource.writeCharacteristic(
      BleConstants.trainingModeControlUuid,
      BleConstants.trainingModeStop.toString(),
    );
  }

  /// Enable data stream notifications
  Future<void> enableDataStreamNotifications(
      Function(List<int>) onDataReceived) async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);

      // Enable notifications and listen for training data
      await bleTestingDataSource
          .enableTrainingDataNotifications(onDataReceived);
    } catch (e) {
      rethrow;
    }
  }

  /// Disable data stream notifications
  Future<void> disableDataStreamNotifications() async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      await bleTestingDataSource.disableTrainingDataNotifications();
      // Note: Subscription cleanup now handled properly in BleTrainingModeService
    } catch (e) {
      // Silently handle errors
    }
  }


  /// Verify BLE datasource has training characteristics
  bool hasTrainingCharacteristics() {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    return bleTestingDataSource.hasTrainingCharacteristics();
  }

  /// Initialize BLE testing controller with device
  Future<void> initializeBleTestingController(String deviceId) async {
    await ref
        .read(bleTestingControllerProvider.notifier)
        .initializeWithDevice(deviceId);
    await Future.delayed(const Duration(milliseconds: 1000));
  }

}
