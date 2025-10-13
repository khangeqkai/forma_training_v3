import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/services/max_pull_stats_calculation_service.dart';
import '../../domain/usecases/get_best_max_pull_data_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../data/datasources/best_max_pull_settings_datasource.dart';

part 'best_max_pull_providers.g.dart';

@riverpod
MaxPullStatsCalculationService maxPullStatsCalculationService(
  Ref ref,
) {
  return MaxPullStatsCalculationService();
}

@riverpod
GetBestMaxPullDataUseCase getBestMaxPullDataUseCase(
  Ref ref,
) {
  return GetBestMaxPullDataUseCase(
    ref.read(maxPullSessionRepositoryProvider),
    ref.read(maxPullStatsCalculationServiceProvider),
  );
}

@riverpod
Future<BestMaxPullSettingsDataSource> bestMaxPullSettingsDataSource(
  Ref ref,
) async {
  final prefs = await SharedPreferences.getInstance();
  return BestMaxPullSettingsDataSource(prefs);
}