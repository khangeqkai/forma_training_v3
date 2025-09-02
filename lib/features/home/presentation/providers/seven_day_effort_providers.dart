import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/get_seven_day_effort_data_usecase.dart';
import '../../domain/services/effort_stats_calculation_service.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../../train/presentation/providers/endurance_session_providers.dart';

part 'seven_day_effort_providers.g.dart';

@riverpod
EffortStatsCalculationService effortStatsCalculationService(Ref ref) {
  return EffortStatsCalculationService();
}

@riverpod
GetSevenDayEffortDataUseCase getSevenDayEffortDataUseCase(Ref ref) {
  final sessionRepository = ref.watch(maxPullSessionRepositoryProvider);
  final enduranceRepository = ref.watch(enduranceSessionRepositoryProvider);
  final calculationService = ref.watch(effortStatsCalculationServiceProvider);
  
  return GetSevenDayEffortDataUseCase(
    sessionRepository,
    enduranceRepository,
    calculationService,
  );
}