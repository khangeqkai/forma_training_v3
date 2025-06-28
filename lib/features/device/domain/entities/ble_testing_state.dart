import 'package:freezed_annotation/freezed_annotation.dart';
import 'discovered_characteristic_entity.dart';

part 'ble_testing_state.freezed.dart';

@freezed
class BleTestingState with _$BleTestingState {
  const factory BleTestingState({
    @Default(false) bool isLoading,
    @Default(false) bool isDiscovering,
    @Default({}) Map<String, String> characteristicValues,
    @Default({}) Map<String, bool> readingStates,
    @Default({}) Map<String, bool> writingStates,
    @Default({}) Map<String, String> operationErrors,
    @Default([]) List<DiscoveredCharacteristicEntity> discoveredCharacteristics,
    String? connectedDeviceId,
    String? connectionError,
    String? discoveryError,
    DateTime? lastOperationTime,
  }) = _BleTestingState;
}

@freezed
class BleCharacteristicOperation with _$BleCharacteristicOperation {
  const factory BleCharacteristicOperation.read({
    required String uuid,
    required String name,
  }) = _ReadOperation;
  
  const factory BleCharacteristicOperation.write({
    required String uuid,
    required String name,
    required String value,
  }) = _WriteOperation;
}

@freezed 
class BleOperationResult with _$BleOperationResult {
  const factory BleOperationResult.success({
    required String uuid,
    String? value,
  }) = _SuccessResult;
  
  const factory BleOperationResult.error({
    required String uuid,
    required String message,
  }) = _ErrorResult;
}