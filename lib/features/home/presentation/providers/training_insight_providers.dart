import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../analytics/presentation/providers/training_history_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../train/presentation/controllers/training_profile_controller.dart';
import '../../../train/presentation/providers/training_profile_providers.dart';
import '../../domain/entities/effort_signal_entity.dart';
import '../../domain/entities/recent_performances_entity.dart';
import '../../domain/entities/training_load_entity.dart';
import '../../domain/services/effort_signal_service.dart';
import '../../domain/services/training_load_service.dart';
import '../../domain/usecases/get_effort_signal_usecase.dart';
import '../../domain/usecases/watch_session_performances_usecase.dart';

part 'training_insight_providers.g.dart';

@riverpod
WatchSessionPerformancesUseCase watchSessionPerformancesUseCase(Ref ref) {
  return WatchSessionPerformancesUseCase(
    ref.watch(trainingHistoryRepositoryProvider),
    ref.watch(sessionPerformanceCalculatorProvider),
  );
}

/// What the user's recent training sessions achieved. Updates when a
/// session is saved, edited or deleted.
@riverpod
GetEffortSignalUseCase getEffortSignalUseCase(Ref ref) {
  return GetEffortSignalUseCase(
    ref.watch(trainingProfileRepositoryProvider),
    const EffortSignalService(),
  );
}

@riverpod
Stream<RecentPerformancesEntity> recentSessionPerformances(Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream.value(
        const RecentPerformancesEntity(performances: [], unreadableCount: 0));
  }
  return ref.watch(watchSessionPerformancesUseCaseProvider)(
      user.id, DateTime.now);
}

/// Recent sessions left out of the Home cards because they can't be read.
@riverpod
Future<int> unreadableRecentSessions(Ref ref) async {
  final recent = await ref.watch(recentSessionPerformancesProvider.future);
  return recent.unreadableCount;
}

/// Time under load for the Home "Last 7 days" card.
@riverpod
Future<TrainingLoadEntity> trainingLoad(Ref ref) async {
  final recent = await ref.watch(recentSessionPerformancesProvider.future);
  return const TrainingLoadService()
      .calculate(recent.performances, DateTime.now());
}

/// The workout whose last runs felt and went the same way, if any.
@riverpod
Future<EffortSignalEntity?> effortSignal(Ref ref) async {
  // The signal compares the workout as it is now: editing it (from this
  // card or elsewhere) works it out again.
  ref.watch(trainingProfileControllerProvider.select((s) => s.profiles));
  final recent = await ref.watch(recentSessionPerformancesProvider.future);
  return ref.watch(getEffortSignalUseCaseProvider)(
      recent.performances, DateTime.now());
}
