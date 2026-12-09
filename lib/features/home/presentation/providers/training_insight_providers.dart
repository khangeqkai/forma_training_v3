import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../../../analytics/presentation/providers/training_history_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/effort_signal_entity.dart';
import '../../domain/entities/training_load_entity.dart';
import '../../domain/services/effort_signal_service.dart';
import '../../domain/services/training_load_service.dart';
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
Stream<List<SessionPerformanceEntity>> recentSessionPerformances(Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(watchSessionPerformancesUseCaseProvider)(
      user.id, DateTime.now);
}

/// Time under load for the Home "Last 7 days" card.
@riverpod
Future<TrainingLoadEntity> trainingLoad(Ref ref) async {
  final sessions = await ref.watch(recentSessionPerformancesProvider.future);
  return const TrainingLoadService().calculate(sessions, DateTime.now());
}

/// The workout whose last runs felt and went the same way, if any.
@riverpod
Future<EffortSignalEntity?> effortSignal(Ref ref) async {
  final sessions = await ref.watch(recentSessionPerformancesProvider.future);
  return const EffortSignalService().evaluate(sessions);
}
