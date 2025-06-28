import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/ble_testing_state.dart';
import '../providers/ble_testing_providers.dart';

part 'ble_testing_controller.g.dart';

@riverpod
class BleTestingController extends _$BleTestingController {
  @override
  BleTestingState build() {
    // Set up disposal to prevent memory leaks
    ref.onDispose(() {
      LoggerService.info('BleTestingController: Disposing controller');
      _cleanup();
    });
    
    return const BleTestingState();
  }

  /// Initialize testing session with a connected device
  Future<void> initializeWithDevice(String deviceId) async {
    LoggerService.info('BleTestingController: ===== STARTING INITIALIZATION with device $deviceId =====');
    
    try {
      state = state.copyWith(
        isLoading: true,
        connectionError: null,
      );

      // Use the initialize use case
      final initializeUseCase = ref.read(initializeBleTestingUseCaseProvider);
      await initializeUseCase(deviceId);
      
      state = state.copyWith(
        isLoading: false,
        connectedDeviceId: deviceId,
        lastOperationTime: DateTime.now(),
      );
      
      // Automatically discover characteristics after successful initialization
      _discoverCharacteristics(deviceId);
      
      LoggerService.info('BleTestingController: ===== INITIALIZATION COMPLETED SUCCESSFULLY =====');
      
    } catch (e) {
      LoggerService.error('BleTestingController: ===== INITIALIZATION FAILED - $e =====');
      
      state = state.copyWith(
        isLoading: false,
        connectionError: 'Failed to initialize testing: ${e.toString()}',
      );
    }
  }

  /// Read a characteristic by UUID
  Future<void> readCharacteristic(String uuid, String name) async {
    LoggerService.info('BleTestingController: Reading characteristic $name ($uuid)');
    LoggerService.info('BleTestingController: Current state - connectedDeviceId: ${state.connectedDeviceId}, isLoading: ${state.isLoading}');
    
    if (state.connectedDeviceId == null) {
      LoggerService.error('BleTestingController: Cannot read characteristic - no device connected in state');
      _setOperationError(uuid, 'No device connected');
      return;
    }
    
    try {
      // Set reading state
      final newReadingStates = Map<String, bool>.from(state.readingStates);
      newReadingStates[uuid] = true;
      
      state = state.copyWith(
        readingStates: newReadingStates,
        lastOperationTime: DateTime.now(),
      );

      // Clear any previous error
      _clearOperationError(uuid);
      
      // Use the read use case
      final readUseCase = ref.read(readBleCharacteristicUseCaseProvider);
      final result = await readUseCase(uuid);
      
      // Update state with result
      final newReadingStates2 = Map<String, bool>.from(state.readingStates);
      newReadingStates2[uuid] = false;
      
      result.when(
        success: (uuid, value) {
          final newValues = Map<String, String>.from(state.characteristicValues);
          newValues[uuid] = value ?? 'Empty';
          
          state = state.copyWith(
            characteristicValues: newValues,
            readingStates: newReadingStates2,
            lastOperationTime: DateTime.now(),
          );
          
          LoggerService.info('BleTestingController: Read $name successfully: $value');
        },
        error: (uuid, message) {
          state = state.copyWith(
            readingStates: newReadingStates2,
          );
          
          _setOperationError(uuid, message);
          LoggerService.error('BleTestingController: Failed to read $name - $message');
        },
      );
      
    } catch (e) {
      LoggerService.error('BleTestingController: Failed to read $name - $e');
      
      // Update state with error
      final newReadingStates = Map<String, bool>.from(state.readingStates);
      newReadingStates[uuid] = false;
      
      state = state.copyWith(
        readingStates: newReadingStates,
      );
      
      _setOperationError(uuid, e.toString());
    }
  }

  /// Write to a characteristic by UUID
  Future<void> writeCharacteristic(String uuid, String name, String value) async {
    LoggerService.info('BleTestingController: Writing to characteristic $name ($uuid): $value');
    
    if (state.connectedDeviceId == null) {
      _setOperationError(uuid, 'No device connected');
      return;
    }
    
    try {
      // Set writing state
      final newWritingStates = Map<String, bool>.from(state.writingStates);
      newWritingStates[uuid] = true;
      
      state = state.copyWith(
        writingStates: newWritingStates,
        lastOperationTime: DateTime.now(),
      );

      // Clear any previous error
      _clearOperationError(uuid);
      
      // Use the write use case
      final writeUseCase = ref.read(writeBleCharacteristicUseCaseProvider);
      final result = await writeUseCase(uuid, value);
      
      // Update state with result
      final newWritingStates2 = Map<String, bool>.from(state.writingStates);
      newWritingStates2[uuid] = false;
      
      result.when(
        success: (uuid, _) {
          state = state.copyWith(
            writingStates: newWritingStates2,
            lastOperationTime: DateTime.now(),
          );
          
          LoggerService.info('BleTestingController: Write to $name completed successfully');
        },
        error: (uuid, message) {
          state = state.copyWith(
            writingStates: newWritingStates2,
          );
          
          _setOperationError(uuid, message);
          LoggerService.error('BleTestingController: Failed to write to $name - $message');
        },
      );
      
    } catch (e) {
      LoggerService.error('BleTestingController: Failed to write to $name - $e');
      
      // Update state with error
      final newWritingStates = Map<String, bool>.from(state.writingStates);
      newWritingStates[uuid] = false;
      
      state = state.copyWith(
        writingStates: newWritingStates,
      );
      
      _setOperationError(uuid, e.toString());
    }
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>> getKnownCharacteristics() async {
    final getCharacteristicsUseCase = ref.read(getBleCharacteristicsUseCaseProvider);
    return await getCharacteristicsUseCase();
  }

  /// Check if a characteristic is available on the connected device
  Future<bool> isCharacteristicAvailable(String uuid) async {
    final repository = ref.read(bleTestingRepositoryProvider);
    return await repository.isCharacteristicAvailable(uuid);
  }

  /// Get the actual capabilities of a characteristic from the device
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid) async {
    final repository = ref.read(bleTestingRepositoryProvider);
    return await repository.getCharacteristicCapabilities(uuid);
  }

  /// Clear all operation states
  void clearStates() {
    state = state.copyWith(
      characteristicValues: {},
      readingStates: {},
      writingStates: {},
      operationErrors: {},
    );
  }

  /// Discover all available characteristics on the connected device
  Future<void> discoverCharacteristics() async {
    if (state.connectedDeviceId == null) {
      LoggerService.warning('BleTestingController: Cannot discover characteristics - no device connected');
      return;
    }
    
    await _discoverCharacteristics(state.connectedDeviceId!);
  }

  /// Internal method to discover characteristics
  Future<void> _discoverCharacteristics(String deviceId) async {
    LoggerService.info('BleTestingController: Starting characteristic discovery for device $deviceId');
    
    try {
      state = state.copyWith(
        isDiscovering: true,
        discoveryError: null,
      );

      final discoverUseCase = ref.read(discoverBleCharacteristicsUseCaseProvider);
      final discoveredCharacteristics = await discoverUseCase(deviceId);

      state = state.copyWith(
        isDiscovering: false,
        discoveredCharacteristics: discoveredCharacteristics,
        lastOperationTime: DateTime.now(),
      );

      LoggerService.info('BleTestingController: Discovery completed - found ${discoveredCharacteristics.length} characteristics');
      
    } catch (e) {
      LoggerService.error('BleTestingController: Characteristic discovery failed - $e');
      
      state = state.copyWith(
        isDiscovering: false,
        discoveryError: 'Failed to discover characteristics: ${e.toString()}',
      );
    }
  }

  /// Check initialization status (for debugging)
  void checkInitializationStatus() {
    LoggerService.info('BleTestingController: === INITIALIZATION STATUS CHECK ===');
    LoggerService.info('BleTestingController: connectedDeviceId: ${state.connectedDeviceId}');
    LoggerService.info('BleTestingController: isLoading: ${state.isLoading}');
    LoggerService.info('BleTestingController: isDiscovering: ${state.isDiscovering}');
    LoggerService.info('BleTestingController: connectionError: ${state.connectionError}');
    LoggerService.info('BleTestingController: discoveryError: ${state.discoveryError}');
    LoggerService.info('BleTestingController: discoveredCharacteristics: ${state.discoveredCharacteristics.length}');
    LoggerService.info('BleTestingController: lastOperationTime: ${state.lastOperationTime}');
    LoggerService.info('BleTestingController: === END STATUS CHECK ===');
  }

  /// Helper methods
  void _setOperationError(String uuid, String error) {
    final newErrors = Map<String, String>.from(state.operationErrors);
    newErrors[uuid] = error;
    
    state = state.copyWith(
      operationErrors: newErrors,
      lastOperationTime: DateTime.now(),
    );
  }

  void _clearOperationError(String uuid) {
    if (state.operationErrors.containsKey(uuid)) {
      final newErrors = Map<String, String>.from(state.operationErrors);
      newErrors.remove(uuid);
      
      state = state.copyWith(
        operationErrors: newErrors,
      );
    }
  }

  void _cleanup() async {
    try {
      final repository = ref.read(bleTestingRepositoryProvider);
      await repository.cleanup();
    } catch (e) {
      LoggerService.error('BleTestingController: Cleanup failed - $e');
    }
  }
}