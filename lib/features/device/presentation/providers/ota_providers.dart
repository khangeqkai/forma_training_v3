import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/datasources/firmware_remote_datasource.dart';
import '../../data/datasources/ota_ble_datasource.dart';
import '../../data/repositories/firmware_repository_impl.dart';
import '../../domain/repositories/firmware_repository.dart';
import '../../domain/entities/firmware_entity.dart';
import '../../domain/usecases/check_firmware_updates_usecase.dart';
import '../../domain/usecases/download_firmware_usecase.dart';
import '../../domain/usecases/start_ota_update_usecase.dart';
import '../../domain/usecases/monitor_ota_progress_usecase.dart';
import '../../domain/usecases/abort_ota_update_usecase.dart';

part 'ota_providers.g.dart';

// Data Sources

@Riverpod(keepAlive: true)
FirmwareRemoteDataSource firmwareRemoteDataSource(Ref ref) {
  return FirmwareRemoteDataSourceImpl(ref.read(supabaseClientProvider));
}

@Riverpod(keepAlive: true)
OtaBleDataSource otaBleDataSource(Ref ref) {
  final dataSource = OtaBleDataSourceImpl();
  
  // Set up disposal to prevent resource leaks
  ref.onDispose(() {
    dataSource.dispose();
  });
  
  return dataSource;
}

// Repository

@Riverpod(keepAlive: true)
FirmwareRepository firmwareRepository(Ref ref) {
  final repository = FirmwareRepositoryImpl(
    remoteDataSource: ref.read(firmwareRemoteDataSourceProvider),
    otaBleDataSource: ref.read(otaBleDataSourceProvider),
  );

  // Set up disposal for OTA resources
  ref.onDispose(() {
    repository.disposeOta();
  });

  return repository;
}

// Use Cases

@riverpod
CheckFirmwareUpdatesUseCase checkFirmwareUpdatesUseCase(Ref ref) {
  return CheckFirmwareUpdatesUseCase(ref.read(firmwareRepositoryProvider));
}

@riverpod
DownloadFirmwareUseCase downloadFirmwareUseCase(Ref ref) {
  return DownloadFirmwareUseCase(ref.read(firmwareRepositoryProvider));
}

@riverpod
StartOtaUpdateUseCase startOtaUpdateUseCase(Ref ref) {
  return StartOtaUpdateUseCase(ref.read(firmwareRepositoryProvider));
}

@riverpod
MonitorOtaProgressUseCase monitorOtaProgressUseCase(Ref ref) {
  return MonitorOtaProgressUseCase(ref.read(firmwareRepositoryProvider));
}

@riverpod
AbortOtaUpdateUseCase abortOtaUpdateUseCase(Ref ref) {
  return AbortOtaUpdateUseCase(ref.read(firmwareRepositoryProvider));
}

// Derived providers for specific functionality

@riverpod
Future<List<FirmwareEntity>> availableFirmware(Ref ref) async {
  final useCase = ref.read(checkFirmwareUpdatesUseCaseProvider);
  final result = await useCase();
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (firmware) => firmware,
  );
}

@riverpod
Future<List<FirmwareEntity>> firmwareUpdatesForDevice(
  Ref ref, {
  String? currentVersion,
  String? hardwareVersion,
  bool stableOnly = true,
}) async {
  final useCase = ref.read(checkFirmwareUpdatesUseCaseProvider);
  final result = await useCase(
    currentVersion: currentVersion,
    hardwareVersion: hardwareVersion,
    stableOnly: stableOnly,
  );
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (firmware) => firmware,
  );
}