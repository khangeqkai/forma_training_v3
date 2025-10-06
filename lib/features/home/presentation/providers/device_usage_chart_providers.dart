import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/device_usage_chart_remote_datasource.dart';
import '../../data/repositories/device_usage_chart_repository_impl.dart';
import '../../domain/repositories/device_usage_chart_repository.dart';
import '../../domain/usecases/get_device_usage_distribution_usecase.dart';

part 'device_usage_chart_providers.g.dart';

/// Provides device usage chart remote data source
@riverpod
DeviceUsageChartRemoteDataSource deviceUsageChartRemoteDataSource(
  DeviceUsageChartRemoteDataSourceRef ref,
) {
  return DeviceUsageChartRemoteDataSourceImpl();
}

/// Provides device usage chart repository
@riverpod
DeviceUsageChartRepository deviceUsageChartRepository(
  DeviceUsageChartRepositoryRef ref,
) {
  final remoteDataSource = ref.watch(deviceUsageChartRemoteDataSourceProvider);
  return DeviceUsageChartRepositoryImpl(remoteDataSource);
}

/// Provides get device usage distribution use case
@riverpod
GetDeviceUsageDistributionUseCase getDeviceUsageDistributionUseCase(
  GetDeviceUsageDistributionUseCaseRef ref,
) {
  final repository = ref.watch(deviceUsageChartRepositoryProvider);
  return GetDeviceUsageDistributionUseCase(repository);
}
