import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/training_history_local_datasource.dart';
import '../../data/repositories/training_history_repository_impl.dart';
import '../../domain/repositories/training_history_repository.dart';
import '../../domain/services/session_performance_calculator.dart';

part 'training_history_providers.g.dart';

@riverpod
TrainingHistoryLocalDataSource trainingHistoryLocalDataSource(Ref ref) {
  return TrainingHistoryLocalDataSource();
}

@riverpod
TrainingHistoryRepository trainingHistoryRepository(Ref ref) {
  return TrainingHistoryRepositoryImpl(
    ref.watch(trainingHistoryLocalDataSourceProvider),
  );
}

@riverpod
SessionPerformanceCalculator sessionPerformanceCalculator(Ref ref) {
  return const SessionPerformanceCalculator();
}
