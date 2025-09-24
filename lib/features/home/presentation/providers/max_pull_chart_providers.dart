import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/max_pull_chart_remote_datasource.dart';
import '../../data/datasources/max_pull_chart_settings_datasource.dart';
import '../../data/repositories/max_pull_chart_repository_impl.dart';
import '../../domain/repositories/max_pull_chart_repository.dart';
import '../../domain/usecases/get_max_pull_chart_data_usecase.dart';
import '../../domain/usecases/get_user_training_devices_usecase.dart';

part 'max_pull_chart_providers.g.dart';

@riverpod
MaxPullChartRemoteDatasource maxPullChartRemoteDatasource(Ref ref) {
  return MaxPullChartRemoteDatasource();
}

@riverpod
MaxPullChartRepository maxPullChartRepository(Ref ref) {
  final remoteDatasource = ref.watch(maxPullChartRemoteDatasourceProvider);
  return MaxPullChartRepositoryImpl(remoteDatasource);
}

@riverpod
GetMaxPullChartDataUseCase getMaxPullChartDataUseCase(Ref ref) {
  final repository = ref.watch(maxPullChartRepositoryProvider);
  return GetMaxPullChartDataUseCase(repository);
}

@riverpod
GetUserTrainingDevicesUseCase getUserTrainingDevicesUseCase(Ref ref) {
  final repository = ref.watch(maxPullChartRepositoryProvider);
  return GetUserTrainingDevicesUseCase(repository);
}

@riverpod
Future<SharedPreferences> sharedPreferences(Ref ref) async {
  return await SharedPreferences.getInstance();
}

@riverpod
Future<MaxPullChartSettingsDataSource> maxPullChartSettingsDataSource(
  Ref ref,
) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return MaxPullChartSettingsDataSource(prefs);
}