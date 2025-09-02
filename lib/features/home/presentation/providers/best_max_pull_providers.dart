import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/max_pull_stats_calculation_service.dart';
import '../../domain/usecases/get_best_max_pull_data_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';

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