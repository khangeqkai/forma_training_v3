import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/workout_history_entity.dart';
import '../../domain/services/fade_analysis_service.dart';
import '../../domain/usecases/get_workout_history_usecase.dart';
import 'training_history_providers.dart';

part 'workout_insight_providers.g.dart';

@riverpod
GetWorkoutHistoryUseCase getWorkoutHistoryUseCase(Ref ref) {
  return GetWorkoutHistoryUseCase(
    ref.watch(trainingHistoryRepositoryProvider),
    ref.watch(sessionPerformanceCalculatorProvider),
  );
}

/// A session with the earlier runs of its workout on the same edge.
@riverpod
Future<WorkoutHistoryEntity> workoutHistory(Ref ref, String sessionId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    throw StateError('Sign in to see your training history');
  }
  return ref.watch(getWorkoutHistoryUseCaseProvider)(
    userId: user.id,
    sessionId: sessionId,
  );
}

/// Where the session faded and failed, and whether earlier runs did too.
@riverpod
Future<FadeAnalysisEntity> fadeAnalysis(Ref ref, String sessionId) async {
  final history = await ref.watch(workoutHistoryProvider(sessionId).future);
  return const FadeAnalysisService().analyse(history.current, history.earlier);
}
