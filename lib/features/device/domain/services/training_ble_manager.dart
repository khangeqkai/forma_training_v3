import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../presentation/providers/ble_testing_providers.dart';

class TrainingBleManager {
  final Ref ref;
  StreamSubscription? _dataStreamSubscription;

  TrainingBleManager(this.ref);

  /// Check if training characteristics are available
  Future<bool> checkTrainingCharacteristics(String deviceId) async {
    try {
      LoggerService.info('TrainingBleManager: Checking training characteristics for device $deviceId');
      
      // First ensure the BLE testing controller is initialized
      await ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(deviceId);
      
      // Wait a moment for initialization to complete
      await Future.delayed(const Duration(milliseconds: 1000)); // Increased delay
      
      // Check if training characteristics are available
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      final hasTrainingChars = bleTestingDataSource.hasTrainingCharacteristics();
      
      LoggerService.info('TrainingBleManager: BLE data source hasTrainingCharacteristics: $hasTrainingChars');
      
      // If not found, let's try to trigger characteristic discovery
      if (!hasTrainingChars) {
        LoggerService.info('TrainingBleManager: Training characteristics not found, triggering discovery...');
        await ref.read(bleTestingControllerProvider.notifier).discoverCharacteristics();
        await Future.delayed(const Duration(milliseconds: 500));
        
        final hasTrainingCharsAfterDiscovery = bleTestingDataSource.hasTrainingCharacteristics();
        LoggerService.info('TrainingBleManager: After discovery - hasTrainingCharacteristics: $hasTrainingCharsAfterDiscovery');
        
        return hasTrainingCharsAfterDiscovery;
      }
      
      return hasTrainingChars;
      
    } catch (e) {
      LoggerService.warning('TrainingBleManager: Training characteristics not available - $e');
      return false;
    }
  }

  /// Send start command to device
  Future<void> sendStartCommand() async {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    await bleTestingDataSource.writeCharacteristic(
      BleConstants.trainingModeControlUuid,
      BleConstants.trainingModeStart.toString(),
    );
  }

  /// Send stop command to device
  Future<void> sendStopCommand() async {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    await bleTestingDataSource.writeCharacteristic(
      BleConstants.trainingModeControlUuid,
      BleConstants.trainingModeStop.toString(),
    );
  }

  /// Enable data stream notifications
  Future<void> enableDataStreamNotifications(Function(List<int>) onDataReceived) async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      
      // Enable notifications and listen for training data
      await bleTestingDataSource.enableTrainingDataNotifications(onDataReceived);
      
      LoggerService.logSystemAction(
        action: 'training_notifications_enabled',
        feature: 'training',
        result: 'success',
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_notifications_enable',
        feature: 'training',
        errorMessage: 'Failed to enable training data notifications',
        error: e,
      );
      rethrow;
    }
  }

  /// Disable data stream notifications
  Future<void> disableDataStreamNotifications() async {
    try {
      final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
      await bleTestingDataSource.disableTrainingDataNotifications();
      
      await _dataStreamSubscription?.cancel();
      _dataStreamSubscription = null;
      
      LoggerService.logSystemAction(
        action: 'training_notifications_disabled',
        feature: 'training',
        result: 'success',
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_notifications_disable',
        feature: 'training',
        errorMessage: 'Failed to disable training data notifications',
        error: e,
      );
    }
  }

  /// Verify BLE datasource has training characteristics
  bool hasTrainingCharacteristics() {
    final bleTestingDataSource = ref.read(bleTestingDataSourceProvider);
    return bleTestingDataSource.hasTrainingCharacteristics();
  }

  /// Initialize BLE testing controller with device
  Future<void> initializeBleTestingController(String deviceId) async {
    await ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(deviceId);
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  /// Dispose resources
  void dispose() {
    _dataStreamSubscription?.cancel();
    _dataStreamSubscription = null;
  }
}