import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/ble_testing_datasource.dart';
import '../../data/repositories/ble_testing_repository_impl.dart';
import '../../domain/repositories/ble_testing_repository.dart';
import '../../domain/usecases/initialize_ble_testing_usecase.dart';
import '../../domain/usecases/read_ble_characteristic_usecase.dart';
import '../../domain/usecases/write_ble_characteristic_usecase.dart';
import '../../domain/usecases/write_ble_characteristic_bytes_usecase.dart';
import '../../domain/usecases/get_ble_characteristics_usecase.dart';
import '../../domain/usecases/discover_ble_characteristics_usecase.dart';

// Re-export the controller for easier imports
export '../controllers/ble_testing_controller.dart';

part 'ble_testing_providers.g.dart';

// Data Layer Providers
@Riverpod(keepAlive: true)
BleTestingDataSource bleTestingDataSource(Ref ref) {
  return BleTestingDataSource();
}

@Riverpod(keepAlive: true)
BleTestingRepository bleTestingRepository(Ref ref) {
  final dataSource = ref.watch(bleTestingDataSourceProvider);
  return BleTestingRepositoryImpl(dataSource);
}

// Use Case Providers
@riverpod
InitializeBleTestingUseCase initializeBleTestingUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return InitializeBleTestingUseCase(repository);
}

@riverpod
ReadBleCharacteristicUseCase readBleCharacteristicUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return ReadBleCharacteristicUseCase(repository);
}

@riverpod
WriteBleCharacteristicUseCase writeBleCharacteristicUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return WriteBleCharacteristicUseCase(repository);
}

@riverpod
WriteBleCharacteristicBytesUseCase writeBleCharacteristicBytesUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return WriteBleCharacteristicBytesUseCase(repository);
}

@riverpod
GetBleCharacteristicsUseCase getBleCharacteristicsUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return GetBleCharacteristicsUseCase(repository);
}

@riverpod
DiscoverBleCharacteristicsUseCase discoverBleCharacteristicsUseCase(Ref ref) {
  final repository = ref.watch(bleTestingRepositoryProvider);
  return DiscoverBleCharacteristicsUseCase(repository);
}