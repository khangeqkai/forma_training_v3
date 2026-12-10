import 'dart:async';
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/ble_testing_state.dart';
import '../providers/ble_testing_providers.dart';
import '../../../../core/errors/failures.dart';

part 'ble_testing_controller.g.dart';

@riverpod
class BleTestingController extends _$BleTestingController {
  @override
  BleTestingState build() {
    // Set up disposal to prevent memory leaks
    ref.onDispose(() {
      _cleanup();
    });

    return const BleTestingState();
  }

  /// Initialize testing session with a connected device
  Future<void> initializeWithDevice(String deviceId) async {
    try {
      // Values read from another device must not show as this one's
      final otherDevice = state.connectedDeviceId != deviceId;
      state = state.copyWith(
        isLoading: true,
        connectionError: null,
        connectedDeviceId: otherDevice ? null : state.connectedDeviceId,
        characteristicValues: otherDevice ? {} : state.characteristicValues,
        operationErrors: otherDevice ? {} : state.operationErrors,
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
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        connectionError: 'Failed to initialize testing: ${e.toString()}',
      );
    }
  }

  /// Makes this controller, and the shared BLE connection, target
  /// [deviceId] (when given) before an operation. The connection is shared:
  /// another device's initialisation may have moved it since this controller
  /// last pointed it. Throws when the device can't be targeted.
  Future<void> _targetDevice(String? deviceId) async {
    final target = deviceId ?? state.connectedDeviceId;
    if (target == null) {
      throw const DeviceFailure('No device connected', 'ble_write_failed');
    }
    if (target != state.connectedDeviceId) {
      await initializeWithDevice(target);
      if (state.connectedDeviceId != target) {
        throw DeviceFailure(
            state.connectionError ?? 'Device $target not ready',
            'ble_write_failed');
      }
      return;
    }
    await ref.read(bleTestingRepositoryProvider).ensureDevice(target);
  }

  /// Read a characteristic by UUID. With [deviceId] the read is for that
  /// device only; without, for the device this controller was initialised with.
  Future<void> readCharacteristic(String uuid, String name,
      {String? deviceId}) async {
    if ((deviceId ?? state.connectedDeviceId) == null) {
      _setOperationError(uuid, 'No device connected');
      return;
    }

    try {
      await _targetDevice(deviceId);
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
          final newValues =
              Map<String, String>.from(state.characteristicValues);
          newValues[uuid] = value ?? 'Empty';

          state = state.copyWith(
            characteristicValues: newValues,
            readingStates: newReadingStates2,
            lastOperationTime: DateTime.now(),
          );
        },
        error: (uuid, message) {
          state = state.copyWith(
            readingStates: newReadingStates2,
          );

          _setOperationError(uuid, message);
        },
      );
    } catch (e) {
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
  Future<void> writeCharacteristic(String uuid, String name, String value,
      {String? deviceId}) async {
    if ((deviceId ?? state.connectedDeviceId) == null) {
      _setOperationError(uuid, 'No device connected');
      throw const DeviceFailure('No device connected', 'ble_write_failed');
    }

    try {
      await _targetDevice(deviceId);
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
        },
        error: (uuid, message) {
          state = state.copyWith(
            writingStates: newWritingStates2,
          );

          _setOperationError(uuid, message);
          throw DeviceFailure(message, 'ble_write_failed');
        },
      );
    } on DeviceFailure {
      rethrow;
    } catch (e) {
      // Update state with error
      final newWritingStates = Map<String, bool>.from(state.writingStates);
      newWritingStates[uuid] = false;

      state = state.copyWith(
        writingStates: newWritingStates,
      );

      _setOperationError(uuid, e.toString());
      throw DeviceFailure('$e', 'ble_write_failed');
    }
  }

  /// Write byte array to a characteristic by UUID.
  /// Throws [DeviceFailure] when the write fails (also shown per UUID).
  Future<void> writeCharacteristicBytes(
      String uuid, String name, Uint8List bytes,
      {String? deviceId}) async {
    if ((deviceId ?? state.connectedDeviceId) == null) {
      _setOperationError(uuid, 'No device connected');
      throw const DeviceFailure('No device connected', 'ble_write_failed');
    }

    try {
      await _targetDevice(deviceId);
      // Set writing state
      final newWritingStates = Map<String, bool>.from(state.writingStates);
      newWritingStates[uuid] = true;

      state = state.copyWith(
        writingStates: newWritingStates,
        lastOperationTime: DateTime.now(),
      );

      // Clear any previous error
      _clearOperationError(uuid);

      // Use the write bytes use case
      final writeBytesUseCase = ref.read(writeBleCharacteristicBytesUseCaseProvider);
      final result = await writeBytesUseCase(uuid, bytes);

      // Update state with result
      final newWritingStates2 = Map<String, bool>.from(state.writingStates);
      newWritingStates2[uuid] = false;

      result.when(
        success: (uuid, _) {
          state = state.copyWith(
            writingStates: newWritingStates2,
            lastOperationTime: DateTime.now(),
          );
        },
        error: (uuid, message) {
          state = state.copyWith(
            writingStates: newWritingStates2,
          );

          _setOperationError(uuid, message);
          throw DeviceFailure(message, 'ble_write_failed');
        },
      );
    } on DeviceFailure {
      rethrow;
    } catch (e) {
      // Update state with error
      final newWritingStates = Map<String, bool>.from(state.writingStates);
      newWritingStates[uuid] = false;

      state = state.copyWith(
        writingStates: newWritingStates,
      );

      _setOperationError(uuid, e.toString());
      throw DeviceFailure('$e', 'ble_write_failed');
    }
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>> getKnownCharacteristics() async {
    try {
      final getCharacteristicsUseCase =
          ref.read(getBleCharacteristicsUseCaseProvider);
      return await getCharacteristicsUseCase();
    } catch (e) {
      // Return empty map on error
      return <String, Map<String, dynamic>>{};
    }
  }

  /// Check if a characteristic is available on the connected device
  Future<bool> isCharacteristicAvailable(String uuid) async {
    try {
      final repository = ref.read(bleTestingRepositoryProvider);
      return await repository.isCharacteristicAvailable(uuid);
    } catch (e) {
      // Return false on error - characteristic assumed unavailable
      return false;
    }
  }

  /// Get the actual capabilities of a characteristic from the device
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid) async {
    try {
      final repository = ref.read(bleTestingRepositoryProvider);
      return await repository.getCharacteristicCapabilities(uuid);
    } catch (e) {
      // Return empty capabilities on error
      return <String, bool>{};
    }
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
      return;
    }

    await _discoverCharacteristics(state.connectedDeviceId!);
  }

  /// Internal method to discover characteristics
  Future<void> _discoverCharacteristics(String deviceId) async {
    try {
      state = state.copyWith(
        isDiscovering: true,
        discoveryError: null,
      );

      final discoverUseCase =
          ref.read(discoverBleCharacteristicsUseCaseProvider);
      final discoveredCharacteristics = await discoverUseCase(deviceId);

      state = state.copyWith(
        isDiscovering: false,
        discoveredCharacteristics: discoveredCharacteristics,
        lastOperationTime: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isDiscovering: false,
        discoveryError: 'Failed to discover characteristics: ${e.toString()}',
      );
    }
  }

  /// Check initialization status (for debugging)
  void checkInitializationStatus() {
    // Status check method - no longer logs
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
      // Silently handle cleanup errors
    }
  }
}
